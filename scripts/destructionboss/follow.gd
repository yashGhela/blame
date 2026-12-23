extends State

@export var enemy:CharacterBody3D
var player
@export var follow_speed:= 10

var dist_to_play

func enter():
	player  = get_tree().get_first_node_in_group("Player")

func physics_update(delta:float):
	if !player:
		return
	
	dist_to_play = enemy.global_position.distance_to(player.global_position)
	var dir_to_play = enemy.global_position.direction_to(player.global_position)
	
	enemy.mv.y = 0
	
	enemy.mv+= dir_to_play*follow_speed
	
	if dist_to_play<3.0:
		transition_to("Burst")
	
