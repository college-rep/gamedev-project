extends Node3D

@onready var animation_player=$MovingPlatform/AnimationPlayer
@onready var current_animation="horizontal_movement"
@export var animation_index=0
@onready var animation_list=["horizontal_movement","vertical_movement"]

@onready var respawn_timer = $RespawnTimer
@onready var collision_shape=$MovingPlatform/CollisionShape3D

@onready var is_disappearing=false

# Called when the node enters the scene tree for the first time.
func _ready() -> void: 
	current_animation=animation_list[animation_index]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	pass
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
	if(body.name=="CharacterBody3D" and not is_disappearing):
		print("dead")
		is_disappearing=true
		animation_player.play("vanish")
		await animation_player.animation_finished
