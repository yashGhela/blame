extends CharacterBody3D


@onready var attack_state_machine: Node = $AttackStateMachine
@onready var chase_state_machine: Node = $ChaseStateMachine


@onready var stun: State = $AttackStateMachine/Stun
@onready var destroy_platform: Node = $ChaseStateMachine/DestroyPlatform
@onready var destroy_floor: State = $AttackStateMachine/DestroyFloor


@onready var mode: Node = $Mode
@onready var chase: Node = $Mode/Chase
@onready var attack: Node = $Mode/Attack

var kv: Vector3 = Vector3.ZERO
var mv: Vector3 = Vector3.ZERO
@export var kd = 25.0

var health:=240

@export var vulnerable :=false

@onready var ap: AnimationPlayer = $AnimationPlayer


@onready var state_label: Label = $SubViewport/stateLabel
@onready var sub_state_label: Label = $SubViewport/subStateLabel


func _ready() -> void:
	Signalbus.connect("trigger_dest_plat", on_destroy_plat)
	Signalbus.connect("trigger_attack_arena", on_attack_arena)
	Signalbus.connect("trigger_phase_dest", on_attack_phase_dest)


func _process(delta: float) -> void:
	state_label.text= mode.current_state.name
	
	if mode.current_state==chase:
		sub_state_label.text = chase_state_machine.current_state.name
	else:
		if attack_state_machine.current_state != null:
			sub_state_label.text = attack_state_machine.current_state.name


func _physics_process(delta: float) -> void:

	# Gravity
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	
	rotation.y=0
	# Movement + knockback
	velocity.x = mv.x + kv.x
	velocity.z = mv.z + kv.z

	# Slow down knockback
	kv = kv.move_toward(
		Vector3.ZERO,
		kd * delta
	)

	move_and_slide()



func get_knockback(direction, force,damage):
	health-=damage
	kv =  direction.normalized() * (force * 0.4)
	
func set_stun():
	attack_state_machine.current_state = stun

func on_destroy_plat():
	mode.current_state = chase
	chase_state_machine.current_state = destroy_platform

func on_attack_arena():
	mode.current_state = attack

func on_attack_phase_dest():
	mode.current_state= attack
	attack_state_machine.current_state= destroy_floor
	
