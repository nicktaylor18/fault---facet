class_name Geode
extends Node2D

signal broken(spawn_index: int, world_position: Vector2)

@export var max_health: int = 12
@export var defense: int = 0
@export var health_bar_width: float = 40.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var health_component: HealthComponent = $HealthComponent
@onready var hurtbox_component: HurtBoxComponent = $HurtBoxComponent
@onready var health_bar: ProgressBar = $HealthBar

var spawn_index: int = -1

func _ready() -> void:
	health_component.initialize(max_health, defense)
	health_component.health_changed.connect(_on_health_changed)
	health_component.died.connect(_on_died)

	setup_health_bar()
	_on_health_changed(health_component.current_health, health_component.max_health)

func setup_health_bar() -> void:
	health_bar.size.x = health_bar_width
	health_bar.position = Vector2(-health_bar_width / 2.0, -44.0)

func restore_health(saved_health: int) -> void:
	health_component.restore_health(saved_health)

func _on_health_changed(current_health: int, max_health_value: int) -> void:
	health_bar.max_value = max_health_value
	health_bar.value = current_health

func _on_died() -> void:
	broken.emit(spawn_index, global_position)
	queue_free()
