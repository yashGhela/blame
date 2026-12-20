extends CharacterBody3D

@export var health:=400


@onready var mode: Node = $Mode
@onready var patrol: Node = $Mode/Patrol

@onready var progress_bar: ProgressBar = $SubViewport/ProgressBar
@onready var state_label: Label = $SubViewport/stateLabel
@onready var sub_state_label: Label = $SubViewport/subStateLabel

@onready var patrol_state_machine: Node = $PatrolStateMachine

@export var pathStart:Node3D
@export var path:Path3D
@export var pathFollow:PathFollow3D



func _process(delta: float) -> void:
	progress_bar.value=health
	state_label.text= mode.current_state.name
	
	if mode.current_state==patrol:
		sub_state_label.text = patrol_state_machine.current_state.name
	#else:
		#if attack_state_machine.current_state != null:
			#sub_state_label.text = attack_state_machine.current_state.name

	if health<=0:
		queue_free()
	
	
