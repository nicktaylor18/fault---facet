class_name MineMinimap
extends Control

@export var cell_size: float = 28.0
@export var padding: float = 12.0
@export var background_color: Color = Color("#141716bb")
@export var room_color: Color = Color("#555951")
@export var border_color: Color = Color("#a0a59a")
@export var highlight_color: Color = Color("#c7e6af66")
@export var staircase_color: Color = Color("#e5c477")

var floor_data: FloorData
var current_room: Vector2i
var depth: int = 1
var max_floors: int = 3


func _ready() -> void:
	resized.connect(queue_redraw)


func update_map(data: FloorData, coordinates: Vector2i, floor_depth: int, floor_limit: int) -> void:
	floor_data = data
	current_room = coordinates
	depth = floor_depth
	max_floors = floor_limit
	queue_redraw()


func _draw() -> void:
	if floor_data == null or floor_data.visited_rooms.is_empty():
		return

	draw_rect(Rect2(Vector2.ZERO, size), background_color)

	var visited := floor_data.visited_rooms
	var min_room: Vector2i = visited[0]
	var max_room: Vector2i = visited[0]

	for room in visited:
		min_room = min_room.min(room)
		max_room = max_room.max(room)

	var grid_size := Vector2(max_room - min_room + Vector2i.ONE)
	var available_size := size - Vector2.ONE * padding * 2.0
	var cell: float = minf(cell_size, minf(available_size.x / grid_size.x, available_size.y / grid_size.y))
	var grid_center := (Vector2(min_room) + Vector2(max_room)) / 2.0
	var origin := size / 2.0 - grid_center * cell

	draw_connections(origin, cell)

	for room in visited:
		draw_room(room, origin, cell)


func draw_connections(origin: Vector2, cell: float) -> void:
	for room in floor_data.visited_rooms:
		for direction in [Vector2i.RIGHT, Vector2i.DOWN]:
			var neighbor: Vector2i = room + direction

			if not floor_data.visited_rooms.has(neighbor):
				continue

			var start := origin + Vector2(room) * cell
			var end := origin + Vector2(neighbor) * cell

			draw_line(start, end, border_color, cell * 0.12)


func draw_room(room: Vector2i, origin: Vector2, cell: float) -> void:
	var center := origin + Vector2(room) * cell
	var room_size := Vector2(cell * 0.8, cell * 0.65)
	var rect := Rect2(center - room_size / 2.0, room_size)

	draw_rect(rect, room_color)

	if room == current_room:
		draw_rect(rect, highlight_color)

	draw_rect(rect, border_color, false, 1.0)

	if room == Vector2i.ZERO and depth > 1:
		draw_staircase(center, cell, -1)

	elif room == floor_data.descent_room and depth < max_floors:
		draw_staircase(center, cell, 1)


func draw_staircase(center: Vector2, cell: float, direction: int) -> void:
	var length: float = cell * 0.20
	var width: float = cell * 0.13

	var tip := center + Vector2(0, length * direction)
	var tail := center - Vector2(0, length * direction)

	draw_line(tail, tip, staircase_color, 2.0)
	draw_line(tip, center + Vector2(-width, 0), staircase_color, 2.0)
	draw_line(tip, center + Vector2(width, 0), staircase_color, 2.0)
