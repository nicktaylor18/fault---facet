extends Node2D


func _ready() -> void:
	if not RunState.run_active:
		RunState.start_run()
