extends State


var player
@export var enemy:CharacterBody3D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	enemy.mv= Vector3.ZERO
	
