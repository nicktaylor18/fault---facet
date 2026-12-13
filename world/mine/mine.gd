extends Node2D

const ROOM_SCENE: PackedScene = preload("res://world/rooms/base_room.tscn")
const MAX_FLOORS: int = 3
const STAIR_INTERACTION_RANGE: float = 60.0
const DIRECTIONS = [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]

@export_group("Generation")
@export var min_rooms: int = 8
@export var max_rooms: int = 12

@onready var player: CharacterBody2D = $Player
@onready var room_container: Node2D = $RoomContainer
@onready var room_label: Label = player.get_node("%RoomLabel")
@onready var minimap: MineMinimap = player.get_node("%Minimap")

var room_grid: Array[Vector2i] = []
var current_room: Vector2i = Vector2i.ZERO
var previous_room: Vector2i = Vector2i.ZERO

var active_room: BaseRoom
var active_floor: FloorData

var transitioning: bool = false
var stair_direction: int = 0


func _ready() -> void:
	if not RunState.run_active:
		RunState.start_run()

	select_floor(maxi(1, RunState.current_floor))
	load_room(Vector2i.ZERO, Vector2i.ZERO)


func _physics_process(_delta: float) -> void:
	if transitioning or stair_direction == 0:
		return

	if not Input.is_action_just_pressed("interact"):
		return

	var stairs: Marker2D = active_room.get_node("Stairs")

	if player.global_position.distance_to(stairs.global_position) > STAIR_INTERACTION_RANGE:
		return

	transitioning = true
	change_floor.call_deferred(stair_direction)


# FLOOR MANAGEMENT

func select_floor(depth: int) -> void:
	RunState.current_floor = depth
	active_floor = RunState.get_floor_data(depth)
	room_grid = active_floor.room_grid

	if room_grid.is_empty():
		generate_floor()
		active_floor.descent_room = find_farthest_room()


func change_floor(direction: int) -> void:
	var player_health := player.get_node("HealthComponent") as HealthComponent

	if player_health.is_dead():
		transitioning = false
		return

	var destination: int = RunState.current_floor + direction

	if destination < 1 or destination > MAX_FLOORS:
		transitioning = false
		return

	unload_room()
	select_floor(destination)

	var entry_room: Vector2i = Vector2i.ZERO

	if direction == -1:
		entry_room = active_floor.descent_room

	current_room = entry_room
	load_room(entry_room, Vector2i.ZERO)


# ROOM MANAGEMENT

func load_room(coordinates: Vector2i, entry_direction: Vector2i) -> void:
	var player_health := player.get_node("HealthComponent") as HealthComponent

	if player_health.is_dead():
		transitioning = false
		return

	unload_room()

	previous_room = current_room
	current_room = coordinates

	active_room = ROOM_SCENE.instantiate() as BaseRoom
	active_room.configure(get_room_exits(coordinates))
	active_room.exit_requested.connect(on_exit_requested)
	active_room.add_to_group("active_room")

	room_container.add_child(active_room)

	player.global_position = active_room.get_entry_position(entry_direction)
	player.velocity = Vector2.ZERO

	active_room.populate_enemies(get_room_data(coordinates), RunState.current_floor, coordinates == Vector2i.ZERO)
	active_room.populate_gold()
	active_room.populate_geodes(get_room_data(coordinates))

	configure_stairs()
	update_debug_hud(entry_direction)
	update_minimap()

	transitioning = false


func unload_room() -> void:
	if not is_instance_valid(active_room):
		return

	active_room.save_room_state()
	active_room.hide()
	room_container.remove_child(active_room)
	active_room.queue_free()
	active_room = null


func get_room_data(coordinates: Vector2i) -> RoomData:
	if not active_floor.rooms.has(coordinates):
		active_floor.rooms[coordinates] = RoomData.new()

	return active_floor.rooms[coordinates] as RoomData


# DOORWAY MANAGEMENT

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

	print("Leaving: ", current_room, " | Direction: ", direction, " | Destination: ", destination)

	if not room_grid.has(destination):
		return

	transitioning = true
	load_room.call_deferred(destination, -direction)


# PROCEDURAL GENERATION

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

	print("Generated floor ", RunState.current_floor, ": ", room_grid)


func find_farthest_room() -> Vector2i:
	var visited: Dictionary = {}
	var queue: Array[Vector2i] = [Vector2i.ZERO]
	var farthest: Vector2i = Vector2i.ZERO

	visited[Vector2i.ZERO] = true

	while not queue.is_empty():
		var room: Vector2i = queue.pop_front()
		farthest = room

		for direction in DIRECTIONS:
			var neighbor: Vector2i = room + direction

			if not room_grid.has(neighbor):
				continue

			if visited.has(neighbor):
				continue

			visited[neighbor] = true
			queue.append(neighbor)

	return farthest


# STAIRCASE MANAGEMENT

func configure_stairs() -> void:
	stair_direction = 0

	var stairs: Marker2D = active_room.get_node("Stairs")
	var label: Label = stairs.get_node("StairLabel")

	stairs.hide()

	if current_room == Vector2i.ZERO:
		if RunState.current_floor > 1:
			stair_direction = -1
			label.text = "[E] Ascend"
			stairs.show()

	elif current_room == active_floor.descent_room:
		if RunState.current_floor < MAX_FLOORS:
			stair_direction = 1
			label.text = "[E] Descend"
			stairs.show()


# DEBUG HUD

func update_debug_hud(entry_direction: Vector2i) -> void:
	room_label.text = "Floor: %d\nCurrent room: %s\nPrevious room: %s\nEntry: %s" % [
		RunState.current_floor,
		str(current_room),
		str(previous_room),
		str(entry_direction)
	]


func update_minimap() -> void:
	if not active_floor.visited_rooms.has(current_room):
		active_floor.visited_rooms.append(current_room)

	minimap.update_map(active_floor, current_room, RunState.current_floor, MAX_FLOORS)
