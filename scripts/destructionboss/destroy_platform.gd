extends State



@export var enemy:CharacterBody3D
var player
@onready var ap: AnimationPlayer = $"../../AnimationPlayer"



func enter():
	player  = get_tree().get_first_node_in_group("Player")
	if !player:
		return
	ap.play("dest_plat")
	
	await ap.animation_finished
	
	transition_to("Chase")
	
