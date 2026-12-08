extends Node3D

@onready var animation_player=$MovingPlatform/AnimationPlayer
@onready var current_animation="horizontal_movement"
@onready var platform=$MovingPlatform
@onready var mesh_material=$MovingPlatform/MeshInstance3D.get_active_material(0)

@onready var burn_audio=$BurnAudio

@export var animation_index=0
@onready var animation_list=["horizontal_movement","vertical_movement"]

@onready var respawn_timer = $RespawnTimer
@onready var collision_shape=$MovingPlatform/CollisionShape3D


@onready var is_disappearing=false
@onready var is_moving=false
@onready var movement_speed=5.0

enum Type { NORMAL, VANISH, FIRE,ICE }
@onready var color_type_list:Array[Color]=[Color("00c800"),Color.BLUE,Color.RED,Color.ANTIQUE_WHITE]
@export var platform_type=Type.NORMAL

# Called when the node enters the scene tree for the first time.
func _ready() -> void: 
	add_to_group("platforms")
	current_animation=animation_list[animation_index]
	set_type(platform_type)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if((not platform==null) and is_moving):
		platform.global_position.x+=movement_speed*delta
func disappear():
	print("start disappear")
	collision_shape.set_deferred("disabled", true)
	
	self.visible=false
	respawn_timer.start(3)
	await respawn_timer.timeout
	print("reappear")
	animation_player.seek(0.0, true)
	animation_player.pause()
	collision_shape.disabled=false
	self.visible=true
	is_disappearing=false

func _on_area_3d_body_entered(body: Node3D) -> void:
	if(body.name=="CharacterBody3D"):
		print("dead")
		match platform_type:
			Type.NORMAL:
				pass
			Type.VANISH:
				if(not is_disappearing):
					is_disappearing=true
					animation_player.play("vanish_2")
					await animation_player.animation_finished
			Type.FIRE:
				burn_audio.play()
			Type.ICE:
				pass
	
func move():
	is_moving=true
func stop():
	is_moving=false

func disappear2()->void:
	queue_free()

func set_type(type:int=0)->void:
	platform_type=type
	match platform_type:
		Type.NORMAL:
			mesh_material.albedo_color=Color("00c800")
		Type.VANISH:
			mesh_material.albedo_color=Color.BLUE
		Type.FIRE:
			mesh_material.albedo_color=Color.RED
		Type.ICE:
			mesh_material.albedo_color=Color.ANTIQUE_WHITE
	mesh_material.albedo_color=color_type_list[platform_type]
