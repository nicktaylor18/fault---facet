extends Node2D

const ROOM_SCENE: PackedScene = preload("res://world/rooms/base_room.tscn")

const DIRECTIONS = [
	Vector2i.UP,
	Vector2i.DOWN,
	Vector2i.LEFT,
	Vector2i.RIGHT
]

@onready var player: CharacterBody2D = $Player
@onready var room_container: Node2D = $RoomContainer

@export_group("Generation")
@export var min_rooms: int = 8
@export var max_rooms: int = 12

var room_grid: Array[Vector2i] = []

var current_room: Vector2i = Vector2i.ZERO
var active_room: BaseRoom
var transitioning: bool = false


func _ready() -> void:
	if not RunState.run_active:
		RunState.start_run()

	generate_floor()
	load_room(Vector2i.ZERO, Vector2i.ZERO)


func load_room(coordinates: Vector2i,entry_direction: Vector2i) -> void:
	if is_instance_valid(active_room):
		room_container.remove_child(active_room)
		active_room.queue_free()

	current_room = coordinates

	active_room = ROOM_SCENE.instantiate() as BaseRoom
	room_container.add_child(active_room)
	active_room.add_to_group("active_room")

	active_room.configure(get_room_exits(coordinates))
	active_room.exit_requested.connect(on_exit_requested)

	player.global_position = active_room.get_entry_position(entry_direction)

	player.velocity = Vector2.ZERO
	transitioning = false


func get_room_exits(coordinates: Vector2i) -> Array[Vector2i]:
	var exits: Array[Vector2i] = []

	for direction in DIRECTIONS:
		if room_grid.has(coordinates + direction):
			exits.append(direction)

	return exits


func on_exit_requested(direction: Vector2i) -> void:
	if transitioning:
		return

	var destination: Vector2i = current_room + direction

	if not room_grid.has(destination):
		return

	transitioning = true

	load_room.call_deferred(destination, -direction)


func generate_floor() -> void:
	room_grid.clear()
	room_grid.append(Vector2i.ZERO)

	var room_count: int = randi_range(min_rooms, max_rooms)

	while room_grid.size() < room_count:
		var origin: Vector2i = room_grid.pick_random()
		var direction: Vector2i = DIRECTIONS.pick_random()
		var candidate: Vector2i = origin + direction

		if not room_grid.has(candidate):
			room_grid.append(candidate)

	print("Generated floor: ", room_grid)
	
	
