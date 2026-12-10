class_name HitboxComponent
extends Area2D

@export var damage: int = 10

var always


func _ready() -> void:
	monitoring = true
	monitorable = false
	area_entered.connect(on_area_entered)


func on_area_entered(area: Area2D) -> void:

	if area is HurtBoxComponent:
		var hurtbox_component = area as HurtBoxComponent
		hurtbox_component.receive_hit(damage)
