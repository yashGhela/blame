extends Node3D

var player
@onready var death_screen: CanvasLayer = $DeathScreen


func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	

func _process(delta: float) -> void:
	if player.health<=0:
		death_screen.visible=true
