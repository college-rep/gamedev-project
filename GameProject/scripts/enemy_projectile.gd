extends Area3D


enum type{NORMAL,ICE,FIRE}
var speed=5
var forward_direction:Vector3=Vector3.UP
var damage=30

var velocity:Vector3
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
#	forward_direction = -global_transform.basis.z
	velocity=forward_direction*speed
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

	
func _physics_process(delta: float) -> void:
	global_position+=velocity*delta

func update_velocity()->void:
	forward_direction = -global_transform.basis.z
	velocity=forward_direction*speed

func _on_body_entered(body: Node3D) -> void:
	#if body.has_signal("power_up"):
	if body.name=="CharacterBody3D":
		body.take_damage(damage)
	queue_free()


func _on_area_entered(area: Area3D) -> void:
	queue_free()
