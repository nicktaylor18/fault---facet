class_name HurtBoxComponent
extends Area2D

@export var health_component: HealthComponent

signal knockback_requested(knockback: Vector2)


func _ready() -> void:
	monitoring = false
	monitorable = true


func receive_hit(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if health_component == null:
		push_warning("Hurtbox has no assigned HealthComponent.")
		return
		
	var previous_health: int = health_component.current_health
	health_component.take_damage(amount)
	if health_component.current_health < previous_health and knockback != Vector2.ZERO:
		knockback_requested.emit(knockback)
