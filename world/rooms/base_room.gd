class_name BaseRoom
extends Node2D

const CHASER_SCENE: PackedScene = preload(
	"res://enemies/archetypes/chaser.tscn"
)

const BRUTE_SCENE: PackedScene = preload(
	"res://enemies/archetypes/brute.tscn"
)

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

		data.enemy_spawns.append({
			"scene": enemy_scene,
			"position": $Enemies.to_local(marker.global_position)
		})


func populate_enemies(data: RoomData,depth: int,is_start_room: bool) -> void:
	if is_start_room:
		return
	if not data.encounter_generated:
		generate_encounter(data, depth, is_start_room)

	for spawn in data.enemy_spawns:
		var enemy_scene: PackedScene = spawn["scene"]
		var enemy := enemy_scene.instantiate() as BaseEnemy

		enemy.depth = depth
		enemy.position = spawn["position"]

		$Enemies.add_child(enemy)
		
		
