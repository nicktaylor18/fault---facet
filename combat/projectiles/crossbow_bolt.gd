class_name  CrossbowBolt
extends Node2D


@export var speed: float = 500
@export var max_lifetime: float = 1.5

var elapsed_lifetime: float = 0.0
var direction: Vector2 = Vector2.RIGHT


func _physics_process(delta: float) -> void:
	var start_position: Vector2 = global_position
	var end_position: Vector2 = start_position + direction * speed * delta
	
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(start_position,end_position)
	var result:= get_world_2d().direct_space_state.intersect_ray(query)
	
	if not result.is_empty():
		print(result["collider"])
		
	global_position += direction * speed * delta
	elapsed_lifetime += delta
	if elapsed_lifetime >= max_lifetime:
		queue_free()
		return


func launch(launch_direciton: Vector2) -> void:
	direction = launch_direciton.normalized()
	global_rotation = direction.angle()
