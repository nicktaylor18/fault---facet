class_name RoomData
extends RefCounted

# Original encounter
var encounter_generated: bool = false
var enemy_spawns: Array[Dictionary] = []

# Persistent enemy state
var has_enemy_snapshot: bool = false
var enemy_states: Dictionary = {}

# Persistent pickups
var gold_drops: Dictionary = {}
var next_gold_id: int = 0


func reset_enemies() -> void:
	has_enemy_snapshot = false
	enemy_states.clear()
