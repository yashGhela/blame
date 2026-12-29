extends State


@export var enemy:CharacterBody3D
var player
@export var follow_speed:= 10

var dist_to_play
@onready var lg_zcol: CollisionShape3D = $"../../LowerGravityZone/LGZcol"

var done=false

func enter():
	player  = get_tree().get_first_node_in_group("Player")
	lg_zcol.disabled=false
	
	await get_tree().create_timer(5.0).timeout
	
	done=true


func _physics_process(delta: float) -> void:
	dist_to_play = enemy.global_position.distance_to(player.global_position)
	
	if done:
		if dist_to_play>=15.0:
			transition_to("Approach")
		elif dist_to_play<=15.0 and dist_to_play>=10.0:
			transition_to("Shoot")
		elif dist_to_play<=10.0 and dist_to_play>=5.0:
			transition_to("Erupt")
		else:
			transition_to("Knockback")
	
