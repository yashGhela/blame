extends Area3D


@export var player:CharacterBody3D

@export var dmg = 20
@export var hand:Node3D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Player")
	
	await get_tree().create_timer(0.6).timeout
	
	queue_free()

func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("Enemy"):
		player.spawn_hit_effect(hand)
		var kd = global_position.direction_to(body.global_position)
		kd.y=0;
		var kv = 5
		body.get_knockback(kd,kv,dmg)
		player.charge_manager.increase_charge(20)
	
	if body.is_in_group("Battery"):
		player.spawn_hit_effect(hand)
		body.set_status()
	
	if body.is_in_group("Charger"):
		player.spawn_hit_effect(hand)
		body.reduce_charge(25)
		player.charge_manager.increase_charge(75)
	
	if body.is_in_group("StaticItem"):
		player.spawn_hit_effect(hand)
		var hit_dir: Vector3 = (body.global_position - global_position).normalized()
		hit_dir.y += 0.2 
		body.impulse(hit_dir, 40.0)
		
