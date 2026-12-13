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
@onready var room_label: Label = player.get_node("%RoomLabel")

@export_group("Generation")
@export var min_rooms: int = 8
@export var max_rooms: int = 12

var room_grid: Array[Vector2i] = []

var current_room: Vector2i = Vector2i.ZERO
var active_room: BaseRoom
var transitioning: bool = false
var previous_room: Vector2i = Vector2i.ZERO


func _ready() -> void:
	if not RunState.run_active:
		RunState.start_run()

	RunState.current_floor = maxi(1, RunState.current_floor)

	room_grid = RunState.room_grid

	if room_grid.is_empty():
		generate_floor()

	load_room(Vector2i.ZERO, Vector2i.ZERO)


func load_room(coordinates: Vector2i,entry_direction: Vector2i) -> void:
	if is_instance_valid(active_room):
		room_container.remove_child(active_room)
		active_room.queue_free()

	previous_room = current_room
	current_room = coordinates

	active_room = ROOM_SCENE.instantiate() as BaseRoom
	active_room.configure(get_room_exits(coordinates))
	active_room.exit_requested.connect(on_exit_requested)
	active_room.add_to_group("active_room")

	room_container.add_child(active_room)

	player.global_position = active_room.get_entry_position(entry_direction)

	player.velocity = Vector2.ZERO
	active_room.populate_enemies(get_room_data(coordinates),RunState.current_floor,coordinates == Vector2i.ZERO)
	transitioning = false

	room_label.text = (
	"Floor: %d\nCurrent room: %s\nPrevious room: %s\nEntry: %s"
	% [
		RunState.current_floor,
		str(current_room),
		str(previous_room),
		str(entry_direction)
	]
)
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
	
	print(
	"Leaving: ", current_room,
	" | Direction: ", direction,
	" | Destination: ", destination
	)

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
	
	
func get_room_data(coordinates: Vector2i) -> RoomData:
	if not RunState.room_data.has(coordinates):
		RunState.room_data[coordinates] = RoomData.new()

	return RunState.room_data[coordinates] as RoomData
	
	
