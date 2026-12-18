extends State

@export var this:CharacterBody3D

var is_moving_to_start=false

func enter():
	print("Returning to path start")
	
	if this.pathStart == null:
		print("No path Start assigned")
		return
	is_moving_to_start=true
	
#this function uses more restricted nav agent movement to return to the start of the path



func physics_update(_delta:float):
	if !is_moving_to_start:
		return
	print("returning")

	var global_start_point = this.pathStart.global_position
	
	
	
	var dist_to_loc = this.global_position.distance_to(global_start_point)
	
	var flat_pos = Vector3(this.global_position.x, 0.0, this.global_position.z)
	var flat_target = Vector3(global_start_point.x, 0.0, global_start_point.z)
	# Check if we've reached the start point
	if dist_to_loc < 1.0:  # Increased threshold for better detection
		print("Reached path start")
		this.velocity = Vector3.ZERO
		is_moving_to_start = false
		
		# Reset path follow progress
		if this.pathFollow:
			this.pathFollow.progress = 0
		
		# Transition back to FollowPath state
		transition_to("FollowPath")
		return
	
	# Movement using navigation agent

	var dir = flat_pos.direction_to(flat_target)
	this.velocity.x = dir.x * 3.0
	this.velocity.z = dir.z * 3.0
		
		# Look at the target position (not the start point, but the next navigation point)
	var look_target = Vector3(global_start_point.x, this.global_position.y, global_start_point.z)
	if this.global_position.distance_to(look_target) > 0.1:
		this.look_at(look_target, Vector3.UP)
