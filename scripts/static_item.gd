extends RigidBody3D

var damage = 5.0
@export var min_speed = 2.0
var health = 50

var is_launched: bool = false

func _ready() -> void:
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_STATIC
	
	contact_monitor=true
	max_contacts_reported=4
	body_entered.connect(_on_body_entered)
	

func impulse(direction: Vector3, force:float):
	freeze=false
	is_launched=true
	health-=25
	linear_velocity= Vector3.ZERO
	apply_central_impulse(direction.normalized()*force)

func _on_body_entered(body:Node)->void:
	if not is_launched or linear_velocity.length() < min_speed:
		return
		
	if body.is_in_group("Enemy"):
		body.health-=damage
			
		# Optional: Stop dealing damage after the first hit
		is_launched = false
	
