extends Area3D


enum type{NORMAL,ICE,FIRE}
var speed:float=10.0
var forward_direction:Vector3=Vector3.UP
var damage=30
var effect=type.NORMAL
var velocity:Vector3=forward_direction*speed

@onready var original_res:StandardMaterial3D=preload("res://assets/materials/rogue.tres")

@onready var shoot_audio=$ShootAudio
@onready var hit_audio=$HitAudio

@onready var normal_color=Color.WHITE
@onready var ice_color=Color.BLUE
@onready var fire_color=Color(1.0, 0.4, 0.0, 0.5)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	add_to_group("enemy_projectiles")
	#original_res.albedo_color = Color(1.0, 1.0, 1.0, 0.0)
	#original_res.albedo_color = fire_color
func _physics_process(delta: float) -> void:
	global_position+=velocity*delta

func update_velocity(projectile_speed:int=speed)->void:
	self.speed=projectile_speed
	forward_direction = -global_transform.basis.z
	velocity=forward_direction*speed

func _on_body_entered(body: Node3D) -> void:
	if body.name=="CharacterBody3D":
		body.take_damage(damage)
		hit_audio.play()
		print("you got hit")
	queue_free()

func set_effect(effect:int=0):
	self.effect=effect
	

func _on_area_entered(area: Area3D) -> void:
	if(area.is_in_group("enemy_projectiles")):
		return
	queue_free()
