class_name FloorData
extends RefCounted

var room_grid: Array[Vector2i] = []
var rooms: Dictionary = {}
var descent_room: Vector2i = Vector2i.ZERO
var visited_rooms: Array[Vector2i] = []
