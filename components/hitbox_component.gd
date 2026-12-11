class_name HitboxComponent
extends Area2D

@export var damage: int = 10
@export var always_active: bool = false
@export var knockback_strength: float = 0.0

var attack_active: bool = false
var hit_targets: Dictionary = {}


func _ready() -> void:
	monitoring = true
	monitorable = false
	area_entered.connect(on_area_entered)


func on_area_entered(area: Area2D) -> void:
	if always_active or attack_active:
		try_hit(area)

func try_hit(area: Area2D) -> void:
	if area is HurtBoxComponent:
		var hurtbox_component = area as HurtBoxComponent
		if hurtbox_component.health_component == null:
			return
		
		var target_id: int = hurtbox_component.health_component.get_instance_id()
		if not always_active:
			if hit_targets.has(target_id):
				return
			hit_targets[target_id] = true
		
		var knockback_direction: Vector2 = (hurtbox_component.global_position - global_position).normalized()
		var knockback = knockback_strength * knockback_direction
		hurtbox_component.receive_hit(damage,knockback)


func begin_attack() -> void:
	hit_targets.clear()
	attack_active = true
	for area in get_overlapping_areas():
		try_hit(area)


func end_attack() -> void:
	attack_active = false
	
