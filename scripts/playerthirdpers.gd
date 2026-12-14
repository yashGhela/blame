extends CharacterBody3D


const HIT_EFFECT = preload("res://effects/hit_particles.tscn")
const HAND_COL = preload("res://gameplay-elements/handcol.tscn")

var SPEED = 9.0
const JUMP_VELOCITY = 4.5
var PHASE_JUMP_FORCE = 15.0
var RUNNING_SPEED = 14.0
const SNEAK_SPEED = 4.0

var is_attacking:=false
var action_locked := false  # true while jump / phasejump / dash is playing
var was_on_floor := true

@export var hit_pull_distance := 1.0
@export var hit_pull_speed := 8.0
@export var is_phasing:=false
@export var bullet:PackedScene
@export var joy_sens: float = 3.0
@export var mouse_sens =0.003

var hit_effect_spawned = false
var bulletinst

@onready var health_bar: ProgressBar = $"CanvasLayer/health bar"
#@onready var body: MeshInstance3D = $body
@onready var body: Node3D = $larsv1


@onready var basicanims: AnimationPlayer = $basicanims
@onready var hand_1_col: CollisionShape3D = $%handlcol
@onready var hand_2_col: CollisionShape3D = $%handrcol
@onready var enemy_detector: Node = $EnemyDetector
@onready var shotamount: Label = $CanvasLayer/shotamount


@export var handr: Area3D
@export var handl: Area3D


@onready var cam_origin = $CamOrigin
@onready var cam_pitch = $CamOrigin/CamPitch
@onready var pivot: Node3D = $CamOrigin/CamPitch/SpringArm3D
@onready var camera_3d: Camera3D = $CamOrigin/CamPitch/SpringArm3D/Camera3D

@onready var floorcast: RayCast3D = $larsv1/floorcast
@onready var animation_player: AnimationPlayer = $larsv1/AnimationPlayer
@onready var charge_manager: Node = $ChargeManager

var is_running= false

var yaw =0.0
var pitch = deg_to_rad(15.0)

const FIRE_RELOAD=1.5
var fire_shots:=6
var is_reloading=false

const DASH_SPEED = 25.0
const DASH_DURATION = 0.3

const SNAP_COOLDOWN=1.5
var snap_cooldown = false

var jumpnum=1

var is_sneaking= false


var is_dashing = false
var is_snapping= false

var snap_target: Node3D = null
const SNAP_DISTANCE = 1.5
const SNAP_DURATION = 0.25
var can_snap:=false
var dash_timer = 0.0
var hitcounter = 0

var can_run=true
var health = 100

var can_phase_jump:=true

var is_floorslamming= false
var is_phase_jumping = false

var dmg=20

var can_explode= false
var is_exploding= false

var handinstance
var handinstances:Array[Area3D]=[]

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		yaw -= event.relative.x * mouse_sens
		pitch += event.relative.y * mouse_sens
		apply_rotation()

func apply_rotation():
	# Clamp pitch so the camera doesn't flip upside down
	pitch = clamp(pitch, deg_to_rad(-60), deg_to_rad(45))
	
	# Apply to your nodes
	cam_origin.rotation.y = yaw
	cam_pitch.rotation.x = pitch




func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Signalbus.connect("talking",Callable(self,"on_talking_activated"))
	Signalbus.connect("talkingended",Callable(self,"on_talking_ended"))
	Signalbus.connect("burnoutmode", Callable(self, "on_burnout"))
	Signalbus.connect("explosivemode", Callable(self, "on_explosive"))
	Signalbus.connect("hardmode", Callable(self, "on_hard"))
	Signalbus.connect("normalmode", Callable(self, "on_normal"))
	

func on_burnout():
	reset()
	SPEED=5.0
	can_run=false
	
func on_explosive():
	reset()
	can_explode=true

func on_hard():
	reset()
	SPEED=12.0
	RUNNING_SPEED= 18.0
	PHASE_JUMP_FORCE= 20.0
	dmg=30


func on_normal():
	reset()
	
func reset():
	SPEED=9.0
	RUNNING_SPEED=14.0
	PHASE_JUMP_FORCE=15.0
	can_run=true
	dmg=20
	can_explode=false


func _process(delta: float) -> void:
	health_bar.value=health
	shotamount.text= str(fire_shots)
	
	var joy_vector = Input.get_vector("rs_left", "rs_right", "rs_up", "rs_down")
	
	if joy_vector.length() > 0:
		yaw -= joy_vector.x * joy_sens * delta
		pitch += joy_vector.y * joy_sens * delta
		apply_rotation()
	
	if Input.is_action_just_pressed("ui_cancel"):
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE


func _physics_process(delta: float) -> void:
	
	body.rotation.x=0
	if is_attacking and not animation_player.is_playing():
		is_attacking = false
	
	if is_snapping:
		velocity = Vector3.ZERO
		return
	
	var l3_just_pressed = Input.is_action_just_pressed("l3_action")
	var r3_just_pressed = Input.is_action_just_pressed("r3_action")
	
	var l3_held = Input.is_action_pressed("l3_action")
	var r3_held = Input.is_action_pressed("r3_action")
	
	if Input.is_action_just_pressed("hit"):
		
		is_attacking = true
		hit_effect_spawned = false
		hitcounter += 1
		if hitcounter > 3:
			hitcounter = 1
		match hitcounter:
			1: play_action("uppercut"); SPEED = 10.0
			2: play_action("downstrike"); SPEED = 11.0
			3: play_action("downstrikerev"); SPEED = 12.0
	
	if Input.is_action_just_pressed("snap"):
		if is_snapping:
			return
		
		if is_on_floor():
			snap()

	
	
	if (l3_just_pressed and r3_held) or (r3_just_pressed and l3_held) and can_explode:
		explode()
			
			
	if Input.is_action_just_pressed("floorslam"):
		if not is_on_floor():
			airsnap()
	
	if Input.is_action_just_pressed("fire"):
		fire()
	
	if !is_exploding and !is_floorslamming:
		movement(delta)
	move_and_slide()



func movement(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta

		
	
	var on_floor := is_on_floor()
	if on_floor:
		can_phase_jump = true
		is_phase_jumping = false
		if not was_on_floor and not is_attacking and not is_dashing:
			# just landed: release any air action
			action_locked = false
			animation_player.speed_scale = 1.0
	was_on_floor = on_floor

	# Handle jump.
	if Input.is_action_just_pressed("jump"): 
		if is_on_floor():
			velocity.y = JUMP_VELOCITY
			play_action("jump")
		elif can_phase_jump:
			velocity.y = PHASE_JUMP_FORCE
			is_phase_jumping=true
			can_phase_jump=false
			play_action("larsv1animations/phasejump")

		
	if Input.is_action_just_pressed("sneak"):
		is_running=false
		is_sneaking=true
	
	if Input.is_action_just_released("sneak"):
		is_sneaking=false
	
	if Input.is_action_just_pressed("run") and can_run:
		is_running=true
	if Input.is_action_just_released("run"):
		is_running=false
	
	
	
		# Handle dash
	if Input.is_action_just_pressed("dash") and not is_dashing:
		is_dashing = true
		is_phasing=true
		dash_timer = DASH_DURATION
		var input_dir := Input.get_vector("left", "right", "forward", "back")
		
		var cam_forward := -camera_3d.global_transform.basis.z
		var cam_right := -camera_3d.global_transform.basis.x
		
		cam_forward.y = 0
		cam_right.y = 0

		var direction := (
			cam_right * input_dir.x +
			cam_forward * input_dir.y
		).normalized()

	
		if direction == Vector3.ZERO:
			direction = basis.z.normalized()
		#else:
			#direction = -direction  # Dash opposite of movement
		
		velocity.x = -direction.x * DASH_SPEED
		velocity.z = -direction.z * DASH_SPEED
		
		var target_y = atan2(direction.x, direction.z) + deg_to_rad(270)

		body.rotation.y = lerp_angle(
			body.rotation.y,
			target_y,
			10.0 * delta
			)
		
		play_action("dash")

		
	
	if is_dashing:
		dash_timer -= delta
		if dash_timer <= 0:
			is_dashing = false
			is_phasing=false
			# Reset velocity or keep current speed
			velocity.x = 0
			velocity.z = 0
	
	if is_dashing:
		return
	

	var input_dir := Input.get_vector("left", "right", "forward", "back")
	
	var cam_forward := -camera_3d.global_transform.basis.z
	var cam_right := -camera_3d.global_transform.basis.x
	
	cam_forward.y = 0
	cam_right.y = 0

	var direction := (
		cam_right * input_dir.x +
		cam_forward * input_dir.y
	).normalized()

	if direction != Vector3.ZERO:
		if is_running:
			velocity.x = -direction.x * RUNNING_SPEED
			velocity.z = -direction.z * RUNNING_SPEED
			play_locomotion("run")
		elif is_sneaking:
			velocity.x = -direction.x * SNEAK_SPEED
			velocity.z = -direction.z * SNEAK_SPEED
			play_locomotion("larsv1animations/walkrefined")
		else:
			velocity.x = -direction.x * SPEED
			velocity.z = -direction.z * SPEED
			play_locomotion("larsv1animations/walkrefined")
			
		
		var target_y = atan2(direction.x, direction.z) + deg_to_rad(270)

		body.rotation.y = lerp_angle(
				body.rotation.y,
				target_y,
				10.0 * delta
			)

		
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		play_locomotion("idle")


func fire():
	if fire_shots<=0 or is_reloading:
		return
	
	
	fire_shots-=1
	
	bulletinst = bullet.instantiate()
	bulletinst.player= self
	
	get_tree().current_scene.add_child(bulletinst)
	
	bulletinst.global_position = global_position
	
	var target= enemy_detector.get_closest_enemy()
	
	var tween = create_tween()
	
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		bulletinst,
		"global_position",
		target.global_position,
		SNAP_DURATION
	)
	
	play_action("kickshot")
	
	await tween.finished
	
	if bulletinst:
		bulletinst.queue_free()
	
	
	
	
	if fire_shots<=0:
		is_reloading=true
		get_tree().create_timer(FIRE_RELOAD).timeout.connect(
			func():
				is_reloading=false
				fire_shots=6
		)
		

func floorslam():
	is_floorslamming=  true
	
	if floorcast.is_colliding():
		var collider = floorcast.get_collider()
		
		
		
		if collider and collider.is_in_group("Floor") and is_floorslamming:
			var collision_point = floorcast.get_collision_point()
			var collision_normal = floorcast.get_collision_normal()
			
			
			var target_position = collision_point + (collision_point *0.1)
			var tween = create_tween()
			tween.set_trans(Tween.TRANS_SINE)
			tween.set_ease(Tween.EASE_OUT)
			
			

			tween.tween_property(
				self,
				"global_position",
				target_position,
				0.4
			)
			
			play_action("larsv1animations/floorslam")
			
			
			
			var look_direction = collision_point + body.global_position
			look_direction.y = 0

			var target_angle = atan2(
				look_direction.x,
				look_direction.z
			)

			var rotation_tween = create_tween()
			rotation_tween.set_trans(Tween.TRANS_SINE)
			rotation_tween.set_ease(Tween.EASE_OUT)

			rotation_tween.tween_property(
				body,
				"rotation:y",
				target_angle + deg_to_rad(90),
				0.4
			)

			await tween.finished
			
			
			# Make sure we don't continue if something interrupted the snap
			if not is_floorslamming:
				return

			velocity = Vector3.ZERO
			
			
			# Play attack
			basicanims.play("floorslam")
			
		
		await get_tree().create_timer(0.5).timeout

		if is_floorslamming:
			is_floorslamming = false
			action_locked = false
			is_attacking = false
			animation_player.speed_scale = 1.0
			velocity = Vector3.ZERO




func airsnap():
	snap_target = enemy_detector.get_furthest_enemy_in_range()
	
	
	if snap_target==null:
		return
	
	var distance = global_position.distance_to(snap_target.global_position)
	
	snap_target.set_stun()
	
	
	is_snapping=true
	snap_cooldown=true
	
	var direction = snap_target.global_position - global_position
	var angle = atan2(direction.x, direction.z)
	direction = direction.normalized()

	var target_position = snap_target.global_position - direction * SNAP_DISTANCE


	# Face the enemy
	#body.look_at(
		#snap_target.global_position,
		#Vector3.UP
	#)
	#
	#body.rotate_y(deg_to_rad(180))

	# Move player toward enemy
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		self,
		"global_position",
		target_position,
		SNAP_DURATION
	)
	
	var look_direction = snap_target.global_position - body.global_position
	look_direction.y = 0

	var target_angle = atan2(
		look_direction.x,
		look_direction.z
	)

	var rotation_tween = create_tween()
	rotation_tween.set_trans(Tween.TRANS_SINE)
	rotation_tween.set_ease(Tween.EASE_OUT)

	rotation_tween.tween_property(
		body,
		"rotation:y",
		target_angle + deg_to_rad(90),
		SNAP_DURATION
	)
	is_attacking = true
	play_action("larsv1animations/floorslam")
	basicanims.play("floorslam")

	await tween.finished

	# Make sure we don't continue if something interrupted the snap
	
	
	is_snapping = false        # always released, no signals needed
	snap_target = null

	await get_tree().create_timer(SNAP_COOLDOWN).timeout
	snap_cooldown = false
	
	
	

func snap():
	snap_target = enemy_detector.get_furthest_enemy_in_range()
	
	if snap_target==null:
		return
	
	var distance = global_position.distance_to(snap_target.global_position)
	

	
	is_snapping=true
	snap_cooldown=true
	
	var direction = snap_target.global_position - global_position
	direction.y = 0
	direction = direction.normalized()

	var target_position = snap_target.global_position - direction * SNAP_DISTANCE
	target_position.y = global_position.y

	# Face the enemy
	body.look_at(
		snap_target.global_position,
		Vector3.UP
	)
	
	body.rotate_y(deg_to_rad(180))
	
	snap_target.set_stun()

	# Move player toward enemy
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property(
		self,
		"global_position",
		target_position,
		SNAP_DURATION
	)
	is_attacking = true
	
	play_action("larsv1animations/snap")
	await tween.finished

	
	
	is_snapping = false        # always released, no signals needed
	snap_target = null

	await get_tree().create_timer(SNAP_COOLDOWN).timeout
	snap_cooldown = false
	
	
	

	
	
	


func enable_hand_1():
	#hand_1_col.disabled = false
	spawn_hand_col("l")


func disable_hand_1():
	#hand_1_col.disabled = true
	kill_hand_col()


func enable_hand_2():
	#hand_2_col.disabled = false
	spawn_hand_col("r")


func disable_hand_2():
	#hand_2_col.disabled = true
	kill_hand_col()

func spawn_hand_col(side):
	var handinstance = HAND_COL.instantiate()
	
	if side=="r":
		handinstance.hand=handr
		handr.add_child(handinstance)
	else:
		handinstance.hand=handl
		handl.add_child(handinstance)
	
	handinstances.append(handinstance)

func kill_hand_col():
	for instance in handinstances:
		if is_instance_valid(instance):
			instance.queue_free()
	handinstances.clear()
	

func charge_manager_inc(amt:int):
	charge_manager.increase_charge(amt);

func _on_basicanims_animation_finished(anim_name: StringName) -> void:
	if anim_name=="hit_one" or anim_name=="hit_two" or anim_name=="hit_three":
		hand_1_col.disabled=true
		hand_2_col.disabled=true
		
		is_attacking=false
		if is_snapping:
			is_snapping = false
			snap_target = null
		

#right hand

func _on_hand_2_area_body_entered(body: Node3D) -> void:
	
	
	if body.is_in_group("Enemy"):
		spawn_hit_effect(handr)
		if is_snapping:
			body.queue_free()
		var kd = global_position.direction_to(body.global_position)
		kd.y=0;
		var kv = 25
		body.get_knockback(kd,kv,dmg)
		charge_manager.increase_charge(20)
	
	if body.is_in_group("Battery"):
		spawn_hit_effect(handr)
		body.set_status()
	
	if body.is_in_group("Charger"):
		spawn_hit_effect(handr)
		body.reduce_charge(25)
		charge_manager.increase_charge(50)
		

#left hand

func _on_hand_1_area_body_entered(body: Node3D) -> void:
	
	
	
	if body.is_in_group("Enemy"):
		if is_snapping:
			body.queue_free()
		spawn_hit_effect(handl)
		var kd = global_position.direction_to(body.global_position)
		kd.y=0;
		var kv = 10
		body.get_knockback(kd,kv,dmg)
		charge_manager.increase_charge(20)
	
	if body.is_in_group("Battery"):
		spawn_hit_effect(handl)
		body.set_status()
	
	if body.is_in_group("Charger"):
		spawn_hit_effect(handl)
		body.reduce_charge(25)
		charge_manager.increase_charge(50)
		
		
		



func _on_floorcol_body_entered(body: Node3D) -> void:
	if body.is_in_group("Enemy"):
		var kd = global_position.direction_to(body.global_position)
		kd.y=0;
		var kv = 10
		body.get_knockback(kd,kv,dmg)
		charge_manager.increase_charge(20)
	

func explode():
	is_exploding=true
	velocity = Vector3.ZERO
	
	play_action("larsv1animations/explode")
	basicanims.play("explode")
	
	await basicanims.animation_finished
	
	Signalbus.normalmode.emit()
	is_exploding=false


func play_action(anim: StringName) -> void:
	action_locked = true
	if anim=="dash" or anim =="kickshot":
		animation_player.speed_scale=3
	
	elif anim=="larsv1animations/floorslam":
		animation_player.speed_scale=3
	else:
		animation_player.speed_scale=2.5
	
	animation_player.play(anim)
	

func play_locomotion(anim: StringName) -> void:
	if action_locked and not animation_player.is_playing():
		action_locked = false
	if action_locked or is_attacking or not is_on_floor():
		return
	animation_player.speed_scale = 1.0
	if animation_player.current_animation != anim:
		animation_player.play(anim)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name in ["jump", "phasejump", "dash", "kickshot", "uppercut", "downstrike", "downstrikerev"]:
		action_locked = false
		animation_player.speed_scale=1
	
	if anim_name=="larsv1animations/floorslam":
		is_floorslamming=false
	if anim_name=="uppercut" or anim_name=="downstrike" or anim_name=="downstrikerev":
		hand_1_col.disabled=true
		hand_2_col.disabled=true
		kill_hand_col()
		
		is_attacking=false
		if is_snapping:
			is_snapping = false
			snap_target = null
		action_locked = false
		animation_player.speed_scale=1


func _on_explodecol_body_entered(body: Node3D) -> void:
	
	if body.is_in_group("Enemy"):
		
		var kd = global_position.direction_to(body.global_position)
		kd.y=0;
		var kv = 20
		body.get_knockback(kd,kv,60)
		

func spawn_hit_effect(fist: Node3D) -> void:
	
	if hit_effect_spawned:
		return

	hit_effect_spawned = true
	var effect = HIT_EFFECT.instantiate()
	get_tree().current_scene.add_child(effect)
	effect.global_position = fist.global_position
	
	await effect.get_node("AnimationPlayer").animation_finished
	effect.queue_free()
