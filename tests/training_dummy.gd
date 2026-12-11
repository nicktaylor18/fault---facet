extends CharacterBody2D

@export var knockback_deceleration: float = 800

var knockback_velocity: Vector2 = Vector2.ZERO


func apply_knockback(force: Vector2) -> void:
	knockback_velocity = force


func _physics_process(delta: float) -> void:
	velocity = knockback_velocity
	move_and_slide()
	knockback_velocity = velocity.move_toward(Vector2.ZERO,knockback_deceleration * delta)	
