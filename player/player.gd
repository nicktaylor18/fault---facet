extends CharacterBody2D


const CROSSBOW_BOLT: PackedScene = preload("res://combat/projectiles/crossbow_bolt.tscn")

@export var move_speed: float = 180
@export var acceleration: float = 1800
@export var deceleration: float = 2400
@export var ranged_cooldown: float = 0.65

@onready var aim_pivot: Node2D = %AimPivot
@onready var health_component: HealthComponent = $HealthComponent
@onready var melee_weapon: MeleeWeapon = %MeleeWeapon
@onready var attack_origin: Marker2D = %AttackOrigin
@onready var health_bar: ProgressBar = %HealthBar
@onready var health_label: Label = %HealthLabel
@onready var gold_label: Label = %GoldLabel

var ranged_cooldown_remaining: float = 0.0


func _ready() -> void:
	health_component.initialize(
		RunState.max_health,
		RunState.defense
	)
	
	RunState.gold_changed.connect(_on_gold_changed)
	_on_gold_changed(RunState.gold)


func _physics_process(delta: float) -> void:
	ranged_cooldown_remaining = maxf(ranged_cooldown_remaining - delta, 0.0)
	
	update_movement(delta)
	move_and_slide()
	update_aim()
	handle_attack_input()


func update_movement(delta: float) -> void:
	var direction : Vector2 = Input.get_vector("move_left","move_right","move_up","move_down")
	var target_velocity: Vector2 = direction * move_speed


	if direction != Vector2.ZERO:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)


func update_aim() -> void:
	if melee_weapon.is_aim_locked():
		return
	var mouse_position: Vector2 = get_global_mouse_position()
	var pivot_position: Vector2 = aim_pivot.global_position
	var direction: Vector2 = (mouse_position - pivot_position)
	var angle_of_direction: float = direction.angle()
	
	aim_pivot.global_rotation = angle_of_direction


func _on_damage_taken(damage: int) -> void:
	if RunState.run_active:
		RunState.total_damage_taken += damage
		print("Total run damage: ", RunState.total_damage_taken)


func _on_died() -> void:
	set_physics_process(false)
	velocity = Vector2.ZERO

	RunState.reset_enemy_states()
	RunState.current_floor = 1

	get_tree().call_deferred("reload_current_scene")


func _on_health_changed(current_health: int, max_health: int) -> void:
	health_bar.max_value = max_health
	health_bar.value = current_health
	health_label.text = "%d / %d" % [current_health, max_health]


func handle_attack_input() -> void:
	if Input.is_action_pressed("attack_melee"):
		melee_weapon.try_attack(RunState.melee_damage)
	if Input.is_action_pressed("attack_ranged"):
		fire_crossbow()

func fire_crossbow() -> void:
	if ranged_cooldown_remaining > 0:
		return
	var bolt: CrossbowBolt = CROSSBOW_BOLT.instantiate() as CrossbowBolt
	var projectile_parent: Node = get_tree().get_first_node_in_group("active_room")
	if projectile_parent == null:
		projectile_parent = get_tree().current_scene

	projectile_parent.add_child(bolt)
	bolt.global_position = attack_origin.global_position
	var firing_direction: Vector2 = Vector2.RIGHT.rotated(attack_origin.global_rotation)
	bolt.launch(firing_direction,RunState.ranged_damage)
	ranged_cooldown_remaining = ranged_cooldown

func _on_gold_changed(amount: int) -> void:
	gold_label.text = "%d" % amount
