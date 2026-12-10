class_name HurtBoxComponent
extends Area2D

@export var health_component: HealthComponent


func _ready() -> void:
	monitoring = false
	monitorable = true


func receive_hit(amount: int) -> void:
	if health_component == null:
		push_warning("Hurtbox has no assigned HealthComponent.")
		return

	health_component.take_damage(amount)
