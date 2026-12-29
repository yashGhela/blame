extends State


func enter():
	#put animation here for stun 
	await get_tree().create_timer(4.0).timeout
	transition_to("Approach")
