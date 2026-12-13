class_name RoomData
extends RefCounted

# Enemies
var encounter_generated: bool = false
var enemy_spawns: Array[Dictionary] = []
var has_enemy_snapshot: bool = false
var enemy_states: Dictionary = {}

# Pickups
var gold_drops: Dictionary = {}
var next_gold_id: int = 0

# Geodes
var geodes_generated: bool = false
var geode_spawns: Array[Dictionary] = []
var geode_states: Dictionary = {}

func reset_enemies() -> void:
	has_enemy_snapshot = false
	enemy_states.clear()
