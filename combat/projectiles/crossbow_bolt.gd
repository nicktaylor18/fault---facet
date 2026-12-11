class_name  CrossbowBolt
extends Node2D


@export var speed: float = 500
@export var max_lifetime: float = 1.5
@export_flags_2d_physics var collision_mask : int

@onready var hitbox_component: HitboxComponent = %HitboxComponent

var elapsed_lifetime: float = 0.0
var direction: Vector2 = Vector2.RIGHT


func _physics_process(delta: float) -> void:
	var start_position: Vector2 = global_position
	var end_position: Vector2 = start_position + direction * speed * delta
	
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(start_position,end_position,collision_mask)
	query.collide_with_areas = true
	query.hit_from_inside = true
	var result:= get_world_2d().direct_space_state.intersect_ray(query)
	
	if not result.is_empty():
		end_position = result["position"]
		global_position = end_position
		print(result["position"])
		var collider = result["collider"]
		if collider is HurtBoxComponent:
			hitbox_component.try_hit(collider)
		queue_free()
		return

	global_position = end_position
	elapsed_lifetime += delta
	if elapsed_lifetime >= max_lifetime:
		queue_free()
		return


func launch(launch_direction: Vector2, damage: int) -> void:
	direction = launch_direction.normalized()
	global_rotation = direction.angle()
	hitbox_component.damage = damage
