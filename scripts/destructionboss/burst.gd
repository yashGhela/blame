extends State


@export var enemy:CharacterBody3D
var player
@onready var ap: AnimationPlayer = $"../../AnimationPlayer"



func enter():
	player  = get_tree().get_first_node_in_group("Player")
	if !player:
		return
	ap.play("burst")
	
	if ap.animation_finished:
		transition_to("Follow")
