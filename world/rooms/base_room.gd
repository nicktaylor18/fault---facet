class_name BaseRoom
extends Node2D

const CHASER_SCENE: PackedScene = preload("res://enemies/archetypes/chaser.tscn")
const BRUTE_SCENE: PackedScene = preload("res://enemies/archetypes/brute.tscn")
const GOLD_SCENE: PackedScene = preload("res://pickups/gold_pickup.tscn")
const GEODE_SCENE: PackedScene = preload("res://geodes/geode.tscn")

var persistent_data: RoomData

signal exit_requested(direction: Vector2i)

@onready var doors: Node2D = $Doors
@onready var entry_points: Node2D = $PlayerEntryPoints


func configure(exits: Array[Vector2i]) -> void:
	for child in $Doors.get_children():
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
	
	
func generate_encounter(data: RoomData,depth: int,is_start_room: bool) -> void:
	data.encounter_generated = true

	if is_start_room:
		return

	var markers := $EnemySpawnPoints.get_children()
	markers.shuffle()

	var enemy_count: int = mini(markers.size(),randi_range(3, 5) + floori((depth - 1) * 0.8))

	for i in range(enemy_count):
		var marker := markers[i] as Marker2D
		var enemy_scene: PackedScene = CHASER_SCENE

		if randf() < 0.25:
			enemy_scene = BRUTE_SCENE

		data.enemy_spawns.append({"scene": enemy_scene,"position": $Enemies.to_local(marker.global_position)})


func populate_enemies(data: RoomData,depth: int,is_start_room: bool) -> void:
	persistent_data = data

	if is_start_room:
		return

	if not data.encounter_generated:
		generate_encounter(data, depth, is_start_room)

	for i in range(data.enemy_spawns.size()):
		if data.has_enemy_snapshot:
			if not data.enemy_states.has(i):
				continue

		var spawn: Dictionary = data.enemy_spawns[i]
		var enemy_scene: PackedScene = spawn["scene"]
		var enemy := enemy_scene.instantiate() as BaseEnemy

		enemy.depth = depth
		enemy.position = spawn["position"]
		enemy.set_meta("spawn_index", i)

		if data.has_enemy_snapshot:
			enemy.position = data.enemy_states[i]["position"]

		enemy.gold_drop_requested.connect(record_gold_drop)

		$Enemies.add_child(enemy)

		if data.has_enemy_snapshot:
			enemy.health_component.restore_health(data.enemy_states[i]["health"])
		
		
func save_enemy_state() -> void:
	if persistent_data == null:
		return

	persistent_data.has_enemy_snapshot = true
	persistent_data.enemy_states.clear()

	for child in $Enemies.get_children():
		var enemy := child as BaseEnemy

		if enemy == null:
			continue

		if enemy.is_queued_for_deletion():
			continue

		if enemy.health_component.is_dead():
			continue

		var spawn_index: int = enemy.get_meta("spawn_index")

		persistent_data.enemy_states[spawn_index] = {
			"position": enemy.position,
			"health": enemy.health_component.current_health
		}

func record_gold_drop(amount: int, world_position: Vector2) -> void:
	var id: int = persistent_data.next_gold_id
	persistent_data.next_gold_id += 1

	persistent_data.gold_drops[id] = {
		"amount": amount,
		"position": $Pickups.to_local(world_position)
	}

	spawn_gold.call_deferred(id)


func spawn_gold(id: int) -> void:
	if not is_inside_tree():
		return

	if not persistent_data.gold_drops.has(id):
		return

	var data: Dictionary = persistent_data.gold_drops[id]
	var gold := GOLD_SCENE.instantiate() as GoldPickup

	gold.amount = data["amount"]
	gold.position = data["position"]

	gold.picked_up.connect(on_gold_collected.bind(id))

	$Pickups.add_child(gold)


func populate_gold() -> void:
	for id in persistent_data.gold_drops:
		spawn_gold(id)


func on_gold_collected(id: int) -> void:
	persistent_data.gold_drops.erase(id)


func generate_geodes(data: RoomData) -> void:
	data.geodes_generated = true

	var markers := $GeodeSpawnPoints.get_children()
	markers.shuffle()

	var geode_count: int = mini(markers.size(), randi_range(0, 1))

	for i in range(geode_count):
		var marker := markers[i] as Marker2D

		data.geode_spawns.append({
			"position": $Geodes.to_local(marker.global_position),
		"max_health": randi_range(250, 500)
		})

		data.geode_states[i] = {
			"broken": false,
			"health": data.geode_spawns[i]["max_health"]
		}

func populate_geodes(data: RoomData) -> void:
	persistent_data = data

	if not data.geodes_generated:
		generate_geodes(data)

	for i in range(data.geode_spawns.size()):
		if not data.geode_states.has(i):
			continue

		var geode_state: Dictionary = data.geode_states[i]

		if geode_state["broken"]:
			continue

		var spawn: Dictionary = data.geode_spawns[i]
		var geode := GEODE_SCENE.instantiate() as Geode

		geode.spawn_index = i
		geode.position = spawn["position"]
		geode.max_health = spawn["max_health"]
		geode.broken.connect(_on_geode_broken)

		$Geodes.add_child(geode)
		geode.restore_health(geode_state["health"])

func save_geode_state() -> void:
	if persistent_data == null:
		return

	for child in $Geodes.get_children():
		var geode := child as Geode

		if geode == null:
			continue

		if geode.is_queued_for_deletion():
			continue

		persistent_data.geode_states[geode.spawn_index] = {
			"broken": false,
			"health": geode.health_component.current_health
		}

func _on_geode_broken(spawn_index: int, _world_position: Vector2) -> void:
	if persistent_data == null:
		return

	persistent_data.geode_states[spawn_index] = {
		"broken": true,
		"health": 0
	}

func save_room_state() -> void:
	save_enemy_state()
	save_geode_state()
