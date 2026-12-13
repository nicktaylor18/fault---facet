class_name HealthComponent
extends Node

@export var max_health: int = 100
@export var defense: int = 0

var current_health: int

signal health_changed(current_health: int, max_health: int)
signal damage_taken(damage: int)
signal died


func _ready() -> void:
	current_health = max_health


func initialize(new_max_health: int, new_defense: int) -> void:
	max_health = maxi(1, new_max_health)
	defense = maxi(0, new_defense)
	current_health = max_health
	health_changed.emit(current_health, max_health)


func take_damage(amount: int) -> void:
	if amount <= 0 or is_dead():
		return

	var damage: int = maxi(1, amount - defense)
	var previous_health: int = current_health

	current_health = clampi(current_health - damage, 0, max_health)

	var actual_damage: int = previous_health - current_health

	damage_taken.emit(actual_damage)
	health_changed.emit(current_health, max_health)

	if is_dead():
		died.emit()


func heal(amount: int) -> void:
	if amount <= 0 or is_dead():
		return

	current_health = clampi(current_health + amount, 0, max_health)
	health_changed.emit(current_health, max_health)


func is_dead() -> bool:
	return current_health <= 0

func restore_health(saved_health: int) -> void:
	current_health = clampi(saved_health, 1, max_health)
	health_changed.emit(current_health, max_health)
