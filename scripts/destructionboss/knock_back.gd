extends State


@export var enemy:CharacterBody3D
var player
@export var follow_speed:= 10

var dist_to_play
@onready var ap: AnimationPlayer = $"../../AnimationPlayer"

func enter():
	player  = get_tree().get_first_node_in_group("Player")
	ap.play("knockback")
