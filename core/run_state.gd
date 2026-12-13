extends Node

var max_health: int = 100
var melee_damage: int = 10
var ranged_damage: int = 5
var defense: int = 0
var mining_damage: int = 1
var haul: Array = []
var current_floor: int = 0
var elapsed_time: float = 0.0
var total_damage_taken: int = 0
var run_active: bool = false

var room_grid: Array[Vector2i] = []
var room_data: Dictionary = {}
var floors: Dictionary = {}

signal gold_changed(amount: int)

var gold: int = 0:
	set(value):
		gold = maxi(0, value)
		gold_changed.emit(gold)
		
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE

func reset_run() -> void:
	gold = 0
	max_health = 100
	melee_damage = 10
	ranged_damage = 5
	defense = 0
	mining_damage = 1
	haul.clear()
	current_floor = 0
	elapsed_time= 0.0
	total_damage_taken = 0
	run_active = false
	
	room_grid.clear()
	room_data.clear()
	floors.clear()

func start_run() -> void:
	reset_run()
	run_active = true


func end_run() -> void:
	run_active = false


func _process(delta: float) -> void:
	if run_active:
		elapsed_time += delta

func reset_enemy_states() -> void:
	for floor in floors.values():
		for data in floor.rooms.values():
			data.reset_enemies()

func get_floor_data(depth: int) -> FloorData:
	if not floors.has(depth):
		floors[depth] = FloorData.new()

	return floors[depth] as FloorData
	
	
