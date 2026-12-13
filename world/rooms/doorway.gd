class_name Doorway
extends Area2D

signal exit_requested(direction: Vector2i)

@export var direction: Vector2i = Vector2i.UP

@onready var blocker: StaticBody2D = $Blocker
@onready var blocker_shape: CollisionShape2D = $Blocker/CollisionShape2D

var is_open: bool = false


func _ready() -> void:
	body_entered.connect(on_body_entered)


func set_open(value: bool) -> void:
	is_open = value
	$Blocker/CollisionShape2D.disabled = is_open
	$Blocker.visible = not is_open


func on_body_entered(body: Node2D) -> void:
	if not is_open or not body.is_in_group("player"):
		return

	var local_position: Vector2 = to_local(body.global_position)

	if absf(local_position.x) > 80.0:
		return

	if absf(local_position.y) > 40.0:
		return

	exit_requested.emit(direction)
