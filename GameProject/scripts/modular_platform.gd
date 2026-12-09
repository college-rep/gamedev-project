extends Node3D

@onready var animation_player=$MovingPlatform/AnimationPlayer
@onready var current_animation="horizontal_movement"
@onready var platform=$MovingPlatform
@onready var mesh_material:StandardMaterial3D=$MovingPlatform/MeshInstance3D.get_active_material(0)

@onready var texture_list:Array[Texture2D]=[preload("res://assets/textures/ground2.png"),
preload("res://assets/textures/rock.png"),
preload("res://assets/textures/magma.png"),
preload("res://assets/textures/ice.png"),
preload("res://assets/textures/Water.png")]

@onready var burn_audio=$BurnAudio
@onready var freeze_audio=$FreezeAudio

@export var animation_index=0
@onready var animation_list=["horizontal_movement","vertical_movement"]

@onready var respawn_timer = $RespawnTimer
@onready var heal_timer = $HealTimer
@onready var collision_shape=$MovingPlatform/CollisionShape3D


@onready var is_disappearing=false
@onready var is_moving=false
@onready var player_is_on=false
@onready var movement_speed=5.0

@onready var target:CharacterBody3D
enum Type { NORMAL, VANISH, FIRE,ICE,HEAL}
const FIRE_DAMAGE=5
const HEAL_AMOUNT=1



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
		player_is_on=true
		target=body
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
				body.take_damage(FIRE_DAMAGE)
				body.apply_effect(2,3.0)
				start_burn_loop()
			Type.ICE:
				freeze_audio.play()
				start_freeze_loop()
				body.apply_effect(1,3.0)
			Type.HEAL:
				body.apply_effect(0,3.0)
				body.take_damage(-HEAL_AMOUNT)
				start_healing_loop(body)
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
			pass
		Type.VANISH:
			mesh_material.albedo_color=Color.WHITE
		Type.FIRE:
			mesh_material.albedo_color=Color.WHITE
		Type.ICE:
			pass
		Type.HEAL:
			mesh_material.albedo_color=Color(1,1,1,0)
	#mesh_material.albedo_color=color_type_list[platform_type]
	mesh_material.albedo_texture=texture_list[type]



func _on_area_3d_body_exited(body: Node3D) -> void:
	if(body.name=="CharacterBody3D"):
		player_is_on=false
func start_healing_loop(body: Node3D)->void:
	while(player_is_on):
		heal_timer.start(0.1)
		await heal_timer.timeout
		body.take_damage(-HEAL_AMOUNT)

func start_freeze_loop()->void:
	while(player_is_on):
		heal_timer.start(0.5)
		await heal_timer.timeout
		target.apply_effect(1,3.0)

func start_burn_loop()->void:
	while(player_is_on):
		heal_timer.start(0.5)
		await heal_timer.timeout
		target.take_damage(FIRE_DAMAGE)
	
