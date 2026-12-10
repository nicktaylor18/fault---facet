class_name MeleeWeapon
extends Node2D

@onready var attack_visual: Polygon2D = %AttackVisual

enum AttackState {IDLE,WINDUP,ACTIVE,RECOVERY}

var is_attacking: bool = false
var attack_state: AttackState = AttackState.IDLE
var state_timer: float = 0.0

@export var windup_duration: float = 0.08
@export var active_duration: float = 0.12
@export var recovery_duration: float = 0.28


func _ready() -> void:
	change_state(AttackState.IDLE)


func try_attack() -> void:
	if attack_state != AttackState.IDLE:
		return
	
	change_state(AttackState.WINDUP)


func change_state(new_state: AttackState) -> void:
	attack_state = new_state
	
	match attack_state:
		AttackState.IDLE:
			state_timer = 0.0
			attack_visual.hide()
		AttackState.WINDUP:
			state_timer = windup_duration
			attack_visual.hide()
		AttackState.ACTIVE:
			state_timer = active_duration
			attack_visual.show()
		AttackState.RECOVERY:
			state_timer = recovery_duration
			attack_visual.hide()

	print(AttackState.keys()[attack_state])
	
	
func update_attack(delta: float) -> void:
	if attack_state == AttackState.IDLE:
		return
	
	state_timer -= delta
	if state_timer > 0:
		return
	
	match attack_state:
		AttackState.WINDUP:
			change_state(AttackState.ACTIVE)
		AttackState.ACTIVE:
			change_state(AttackState.RECOVERY)
		AttackState.RECOVERY:
			change_state(AttackState.IDLE)

func _physics_process(delta: float) -> void:
	update_attack(delta)
