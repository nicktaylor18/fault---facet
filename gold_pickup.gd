class_name GoldPickup
extends Area2D

@export var amount: int = 1

var collected: bool = false

signal picked_up

func _ready() -> void:
	body_entered.connect(on_body_entered)


func on_body_entered(body: Node2D) -> void:
	if collected:
		return

	if not body.is_in_group("player"):
		return

	collected = true
	RunState.gold += amount
	picked_up.emit()
	queue_free()
