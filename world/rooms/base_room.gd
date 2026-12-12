class_name BaseRoom
extends Node2D

signal exit_requested(direction: Vector2i)

@onready var doors: Node2D = $Doors
@onready var entry_points: Node2D = $PlayerEntryPoints


func configure(exits: Array[Vector2i]) -> void:
	for child in doors.get_children():
		var door := child as Doorway

		door.set_open(exits.has(door.direction))
		door.exit_requested.connect(on_exit_requested)


func on_exit_requested(direction: Vector2i) -> void:
	exit_requested.emit(direction)


func get_entry_position(direction: Vector2i) -> Vector2:
	match direction:
		Vector2i.UP:
			return entry_points.get_node("North").global_position

		Vector2i.DOWN:
			return entry_points.get_node("South").global_position

		Vector2i.LEFT:
			return entry_points.get_node("West").global_position

		Vector2i.RIGHT:
			return entry_points.get_node("East").global_position

	return to_global(Vector2(640, 360))
	
	
