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
	blocker_shape.disabled = is_open
	blocker.visible = not is_open


func on_body_entered(body: Node2D) -> void:
	if is_open and body.is_in_group("player"):
		exit_requested.emit(direction)
