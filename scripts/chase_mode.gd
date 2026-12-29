extends State


@onready var attack_state_machine: Node = $"../../AttackStateMachine"
@onready var chase_state_machine: Node = $"../../ChaseStateMachine"


func enter():
	print("CHASE MODE ENTERED")
	chase_state_machine.process_mode = Node.PROCESS_MODE_INHERIT
	attack_state_machine.process_mode = Node.PROCESS_MODE_DISABLED

	chase_state_machine.current_state = chase_state_machine.initial_state


func exit():
	chase_state_machine.current_state = null
