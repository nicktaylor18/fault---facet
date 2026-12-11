class_name BaseEnemy
extends CharacterBody2D

@export_group("Stats")
@export var max_health: int = 20
@export var defense: int = 0
@export var damage: int = 5

@export_group("Movement")
@export var move_speed: float = 100.0
@export var knockback_deceleration: float = 800.0

@export_group("Combat")
@export var attack_range: float = 32.0
@export var attack_cooldown: float = 0.8

@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox_component: HurtBoxComponent = $HurtBoxComponent
@onready var hitbox_component: HitboxComponent = $HitboxComponent
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D

var navigation_destination: Vector2
var navigation_target_assigned: bool = false

var knockback_velocity: Vector2 = Vector2.ZERO
var target: Node2D

func _ready() -> void:
	target = get_tree().get_first_node_in_group("player") as Node2D
	navigation_agent.target_desired_distance = attack_range
	navigation_agent.velocity_computed.connect(_on_velocity_computed)
	navigation_agent.max_speed = move_speed
	
	health_component.initialize(max_health, defense)
	hitbox_component.damage = damage

	health_component.died.connect(on_died)
	hurtbox_component.knockback_requested.connect(apply_knockback)


func _physics_process(delta: float) -> void:
	navigation_agent.velocity = get_movement_velocity()

	knockback_velocity = knockback_velocity.move_toward(
		Vector2.ZERO,
		knockback_deceleration * delta
	)


func apply_knockback(force: Vector2) -> void:
	knockback_velocity = force


func on_died() -> void:
	queue_free()


func get_movement_velocity() -> Vector2:
	if not is_instance_valid(target):
		return Vector2.ZERO

	if NavigationServer2D.map_get_iteration_id(
		navigation_agent.get_navigation_map()
	) == 0:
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
	velocity = safe_velocity + knockback_velocity
	move_and_slide()
