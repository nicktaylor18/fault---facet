class_name MeleeWeapon
extends Node2D

@onready var attack_visual: Polygon2D = %AttackVisual
@onready var hitbox_component: HitboxComponent = %HitboxComponent

enum AttackState {IDLE,WINDUP,ACTIVE,RECOVERY}

var is_attacking: bool = false
var attack_state: AttackState = AttackState.IDLE
var state_timer: float = 0.0

@export var windup_duration: float = 0.08
@export var active_duration: float = 0.12
@export var recovery_duration: float = 0.28


func _ready() -> void:
	change_state(AttackState.IDLE)


func try_attack(damage: int) -> void:
	if attack_state != AttackState.IDLE:
		return
	
	hitbox_component.damage = damage
	
	change_state(AttackState.WINDUP)


func change_state(new_state: AttackState) -> void:
	attack_state = new_state
	
	match attack_state:
		AttackState.IDLE:
			state_timer = 0.0
			attack_visual.hide()
			hitbox_component.end_attack()
			
		AttackState.WINDUP:
			state_timer = windup_duration
			attack_visual.hide()
			
		AttackState.ACTIVE:
			state_timer = active_duration
			attack_visual.show()
			hitbox_component.begin_attack()
			
		AttackState.RECOVERY:
			state_timer = recovery_duration
			attack_visual.hide()
			hitbox_component.end_attack()
	
	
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


func is_aim_locked() -> bool:
	return attack_state == AttackState.WINDUP or attack_state == AttackState.ACTIVE
