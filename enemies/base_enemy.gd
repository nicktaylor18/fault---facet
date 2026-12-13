class_name BaseEnemy
extends CharacterBody2D

enum EnemyState { CHASE, WINDUP, RECOVERY }

const GOLD_PICKUP: PackedScene = preload(
	"res://pickups/gold_pickup.tscn"
)

@export var gold_reward: int = 1

@export_group("Stats")
@export var max_health: int = 20
@export var defense: int = 0
@export var damage: int = 5

@export_group("Movement")
@export var move_speed: float = 100.0
@export var knockback_deceleration: float = 800.0

@export_group("Combat")
@export var attack_range: float = 32.0
@export var windup_duration: float = 0.2
@export var recovery_duration: float = 0.6
@export var attack_flash_color: Color = Color.RED
@export_flags_2d_physics var obstruction_mask: int = 9

@export_group("Difficulty")
@export_range(1, 100) var depth: int = 1

@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox_component: HurtBoxComponent = $HurtBoxComponent
@onready var hitbox_component: HitboxComponent = $HitboxComponent
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var sprite: Sprite2D = $Sprite2D
@onready var health_bar: ProgressBar = $HealthBar

var current_state: EnemyState = EnemyState.CHASE
var state_timer: float = 0.0
var normal_color: Color

var navigation_destination: Vector2
var navigation_target_assigned: bool = false

var knockback_velocity: Vector2 = Vector2.ZERO
var target: Node2D

signal gold_drop_requested(amount: int, world_position: Vector2)

func _ready() -> void:
	apply_depth_scaling()
	target = get_tree().get_first_node_in_group("player") as Node2D

	navigation_agent.target_desired_distance = 4.0
	navigation_agent.velocity_computed.connect(_on_velocity_computed)
	navigation_agent.max_speed = move_speed

	health_component.initialize(max_health, defense)
	hitbox_component.damage = damage

	health_component.died.connect(on_died)

	if not hurtbox_component.knockback_requested.is_connected(apply_knockback):
		hurtbox_component.knockback_requested.connect(apply_knockback)

	normal_color = sprite.self_modulate

	setup_health_bar()

	health_component.health_changed.connect(on_health_changed)

	on_health_changed(health_component.current_health,health_component.max_health)
func _physics_process(delta: float) -> void:
	update_state(delta)

	if current_state == EnemyState.CHASE:
		navigation_agent.velocity = get_movement_velocity()
	else:
		navigation_agent.velocity = Vector2.ZERO

	knockback_velocity = knockback_velocity.move_toward(
		Vector2.ZERO,
		knockback_deceleration * delta
	)


func apply_depth_scaling() -> void:
	var difficulty: int = maxi(0, depth - 1)

	max_health = roundi(max_health * (1.0 + difficulty * 0.3))
	damage = roundi(damage * (1.0 + difficulty * 0.2))
	defense += floori(difficulty * 0.5)

	var size_multiplier: float = minf(1.3,1.0 + difficulty * 0.065)

	sprite.scale *= size_multiplier
	attack_range *= size_multiplier
	navigation_agent.radius *= size_multiplier

	scale_collision($CollisionShape2D, size_multiplier)
	scale_collision($HurtBoxComponent/CollisionShape2D, size_multiplier)
	scale_collision($HitboxComponent/CollisionShape2D, size_multiplier)


func scale_collision(collider: CollisionShape2D,multiplier: float) -> void:
	var shape := collider.shape.duplicate() as CircleShape2D
	shape.radius *= multiplier
	collider.shape = shape


func update_state(delta: float) -> void:
	match current_state:
		EnemyState.CHASE:
			if can_attack():
				change_state(EnemyState.WINDUP)

		EnemyState.WINDUP:
			state_timer -= delta

			if state_timer <= 0.0:
				perform_attack()
				change_state(EnemyState.RECOVERY)

		EnemyState.RECOVERY:
			state_timer -= delta

			if state_timer <= 0.0:
				change_state(EnemyState.CHASE)


func change_state(new_state: EnemyState) -> void:
	current_state = new_state

	match current_state:
		EnemyState.CHASE:
			state_timer = 0.0
			navigation_target_assigned = false
			sprite.self_modulate = normal_color

		EnemyState.WINDUP:
			state_timer = windup_duration
			sprite.self_modulate = attack_flash_color

		EnemyState.RECOVERY:
			state_timer = recovery_duration
			sprite.self_modulate = normal_color


func can_attack() -> bool:
	if not is_instance_valid(target):
		return false

	if global_position.distance_to(target.global_position) > attack_range:
		return false

	var query := PhysicsRayQueryParameters2D.create(global_position,target.global_position,obstruction_mask)

	query.hit_from_inside = true

	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func perform_attack() -> void:
	if not can_attack():
		return

	hitbox_component.begin_attack()
	hitbox_component.end_attack()


func get_movement_velocity() -> Vector2:
	if not is_instance_valid(target):
		return Vector2.ZERO

	if NavigationServer2D.map_get_iteration_id(navigation_agent.get_navigation_map()) == 0:
		return Vector2.ZERO

	if not navigation_target_assigned or navigation_destination.distance_to(target.global_position) > 8.0:
		navigation_destination = target.global_position
		navigation_agent.target_position = navigation_destination
		navigation_target_assigned = true

	if navigation_agent.is_navigation_finished():
		return Vector2.ZERO

	var next_position: Vector2 = navigation_agent.get_next_path_position()

	return global_position.direction_to(next_position) * move_speed


func _on_velocity_computed(safe_velocity: Vector2) -> void:
	if is_queued_for_deletion():
		return

	if current_state != EnemyState.CHASE:
		safe_velocity = Vector2.ZERO

	velocity = safe_velocity + knockback_velocity
	move_and_slide()


func apply_knockback(force: Vector2) -> void:
	knockback_velocity = force


func on_died() -> void:
	drop_gold()
	queue_free()


func drop_gold() -> void:
	if gold_reward <= 0:
		return
		
	if not gold_drop_requested.get_connections().is_empty():
		gold_drop_requested.emit(gold_reward, global_position)
		return
		
	var gold := GOLD_PICKUP.instantiate() as GoldPickup
	gold.amount = gold_reward

	var container := get_parent() as Node2D
	gold.position = container.to_local(global_position)

	container.add_child.call_deferred(gold)

func setup_health_bar() -> void:
	var sprite_top: float = (
		sprite.position.y
		+ sprite.get_rect().position.y * sprite.scale.y
	)

	health_bar.size.x = 32.0 * sprite.scale.x

	health_bar.position = Vector2(
		-health_bar.size.x / 2.0,
		sprite_top - health_bar.size.y - 5.0
	)


func on_health_changed(current_health: int,max_health: int) -> void:
	health_bar.max_value = max_health
	health_bar.value = current_health
