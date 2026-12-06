extends CharacterBody2D


@export var move_speed: float = 180
@export var acceleration: float = 1800
@export var deceleration: float = 2400

@onready var aim_pivot: Node2D = %AimPivot

func _physics_process(delta: float) -> void:
	update_movement(delta)
	move_and_slide()
	update_aim()
	
func update_movement(delta: float) -> void:
	var direction : Vector2 = Input.get_vector("move_left","move_right","move_up","move_down")
	var target_velocity: Vector2 = direction * move_speed
	
	if direction != Vector2.ZERO:
		velocity = velocity.move_toward(target_velocity, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, deceleration * delta)

func update_aim() -> void:
	var mouse_position: Vector2 = get_global_mouse_position()
	var pivot_position: Vector2 = aim_pivot.global_position
	var direction: Vector2 = (mouse_position - pivot_position)
	var angle_of_direction: float = direction.angle()
	
	aim_pivot.global_rotation = angle_of_direction
	
	
