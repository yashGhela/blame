extends CharacterBody3D


@onready var attack_state_machine: Node = $AttackStateMachine
@onready var chase_state_machine: Node = $ChaseStateMachine


@onready var stun: State = $AttackStateMachine/Stun


@onready var mode: Node = $Mode
@onready var chase: Node = $Mode/Chase
@onready var attack: Node = $Mode/Attack

var kv: Vector3 = Vector3.ZERO
var mv: Vector3 = Vector3.ZERO
@export var kd = 25.0

var health:=240

@export var vulnerable :=false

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
