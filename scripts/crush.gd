extends State



var player:CharacterBody3D
@export var enemy:CharacterBody3D
@export var crush:PackedScene



var has_shot = false
var wait_done= false

var crushinst

var done = false

func _process(delta: float) -> void:
	if enemy.health<=0:
		if crushinst:
			crushinst.queue_free()
	


func enter():
	
	enemy.mv = Vector3.ZERO
	player = get_tree().get_first_node_in_group("Player")
	
	has_shot = false
	wait_done = true
	
	

func hit():
	
	wait_done=false
	if has_shot:
		return
	
	
	crushinst = crush.instantiate()
	get_tree().current_scene.add_child(crushinst)
	
	crushinst.global_position= player.global_position
	
	crushinst.errupt()
	
	if is_instance_valid(crushinst):
		crushinst.queue_free()
		
	
	transition_to("LowerGravity")
	



func physics_update(_delta:float):
	var dist = enemy.global_position.distance_to(player.global_position)
	
	if dist<=10.0:
		Transitioned.emit(self,"Knockback")
	
	
	if dist>=15.0:
		Transitioned.emit(self,"Approach")
