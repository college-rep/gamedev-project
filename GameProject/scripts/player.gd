extends CharacterBody3D

signal died
signal damaged(amount:float)
signal healed(amount:float)
signal power_up

enum effect_type{NORMAL,SLOW,BURN,SHIELD}
@onready var current_effect=effect_type.NORMAL

const ORIGINAL_SPEED = 12.0
@onready var SPEED = 12.0
const JUMP_VELOCITY = 15
const FALL_MULTIPLIER=1.0
const COYOTE_TIME := 0.15
const MAX_HEALTH=100

@export var health_scene:PackedScene
@onready var player_camera=get_node("Camera3D")
@onready var animation_player=$Rogue_Hooded/Rig_Medium/AnimationPlayer

@onready var mouse_position=get_viewport().get_mouse_position()
@onready var hit_audio = $HitAudio
@onready var jump_audio = $JumpAudio
@onready var heal_particle =$GPUParticles3D
@onready var slow_timer = $SlowTimer
@onready var character_texture:StandardMaterial3D=preload("res://assets/materials/rogue.tres")


var _mouse_delta := Vector2.ZERO
var _mouse_delta_relative := Vector2.ZERO
var mouse_sensitivity:float=0.016
var coyote_timer:=COYOTE_TIME
var health:float=MAX_HEALTH
var direction=Vector3.ZERO

var in_game=true
var is_dead=false
var is_being_hit=false

func _ready() -> void:
	print("hello")
	#print(Input.mouse_mode)
	
func _physics_process(delta: float) -> void:
	if(health==0 or not in_game):
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		return
	handle_movement(delta)
	handle_animation()
	#print(_mouse_delta_relative)
func take_damage(amount)->void:
	var health_effect=health_scene.instantiate()
	add_child(health_effect)
	if((health-amount)<=0 and not is_being_hit):
		health=0
		animation_player.play("Rogue/Death_A")
		damaged.emit(amount)
		health_effect.start(-amount)
		died.emit()
	elif((health-amount)>MAX_HEALTH):
		health=MAX_HEALTH
		health_effect.queue_free()
		heal_particle.emitting=false
		heal_particle.emitting=true
		damaged.emit(amount)
	elif(amount>0 and not is_being_hit):
		is_being_hit=true
		health-=amount
		animation_player.play("Rogue/Hit_B")
		health_effect.start(-amount)
		damaged.emit(amount)
		if(not hit_audio.playing):
			hit_audio.play()
		start_hit_counter()
	elif(amount<0):
		#put the heal animation
		health-=amount
		damaged.emit(amount)
		health_effect.start(-amount)
		heal_particle.emitting=false
		heal_particle.emitting=true

func handle_movement(delta: float)->void:
	if is_on_floor():
		coyote_timer=COYOTE_TIME
	else:
		velocity += get_gravity() * delta*(FALL_MULTIPLIER if velocity.y < 0.0 else 1.0)
		coyote_timer-=delta
	# Handle jump.
	if Input.is_action_just_pressed("a") and coyote_timer>0.0:
		velocity.y = JUMP_VELOCITY
		animation_player.play("Rogue/Jump_Full_Short")
		jump_audio.play()

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left_stick_left", "left_stick_right", "left_stick_up", "left_stick_down")
	direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	move_and_slide()
	handle_rotation(delta)
func handle_animation()->void:
	if(health==0):
		return
	elif animation_player.current_animation=="Rogue/Jump_Full_Short":
		pass
	elif animation_player.current_animation=="Rogue/Hit_B":
		pass
	elif direction:
		animation_player.play("Rogue/Running_A")
	else:
		animation_player.play("Rogue/Idle_B")

func handle_rotation(delta: float)->void:
	var input_cam_dir := Input.get_vector("right_stick_left", "right_stick_right", "right_stick_up", "right_stick_down")
	var cam_rotation_x=player_camera.rotation_degrees.x
	if(input_cam_dir.y<-0.2 and cam_rotation_x<60):
		player_camera.rotation_degrees+=Vector3(3,0,0)
		if cam_rotation_x<0:
			player_camera.position-=Vector3(0,15*delta,-12*delta)
		else:
			player_camera.position+=Vector3(0,-10*delta,-10*delta)
		
	elif(input_cam_dir.y>0.2 and cam_rotation_x>-90):
		player_camera.rotation_degrees-=Vector3(3,0,0)
		if(cam_rotation_x<0):
			player_camera.position+=Vector3(0,15*delta,-12*delta)
		else:
			player_camera.position-=Vector3(0,-10*delta,-10*delta)
	if(input_cam_dir.x<-0.2):
		rotation_degrees+=Vector3(0,3,0)
	elif(input_cam_dir.x>0.2):
		rotation_degrees-=Vector3(0,3,0)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_mouse_delta += event.relative
		_mouse_delta_relative = event.relative
		var input_cam_dir :Vector2= event.relative
		var cam_rotation_x=player_camera.rotation_degrees.x
		if(input_cam_dir.y<-0.2 and cam_rotation_x<60):
			player_camera.rotation_degrees+=Vector3(3,0,0)
			if cam_rotation_x<0:
				player_camera.position-=Vector3(0,15*mouse_sensitivity,-12*mouse_sensitivity)
			else:
				player_camera.position+=Vector3(0,-10*mouse_sensitivity,-10*mouse_sensitivity)
			
		elif(input_cam_dir.y>0.2 and cam_rotation_x>-90):
			player_camera.rotation_degrees-=Vector3(3,0,0)
			if(cam_rotation_x<0):
				player_camera.position+=Vector3(0,15*mouse_sensitivity,-12*mouse_sensitivity)
			else:
				player_camera.position-=Vector3(0,-10*mouse_sensitivity,-10*mouse_sensitivity)
		if(input_cam_dir.x<-0.2):
			rotation_degrees+=Vector3(0,3,0)
		elif(input_cam_dir.x>0.2):
			rotation_degrees-=Vector3(0,3,0)

func start_hit_counter()->void:
	$HitTimer.start(1)
	await $HitTimer.timeout
	is_being_hit=false

func apply_effect(effect:int=0,time:float=3):
	match effect:
		effect_type.NORMAL:
			cleanse()
		effect_type.SLOW:
			apply_slow(time)
		effect_type.BURN:
			apply_burn(time)

func apply_slow(time:float=3)->void:
	if(not slow_timer.is_stopped()):
		slow_timer.start(time)
	else:
		current_effect=effect_type.SLOW
		SPEED=SPEED*0.5
		character_texture.albedo_color=Color(0.0, 0.0, 1.0, 1.0)
		slow_timer.start(time)
		await slow_timer.timeout
		SPEED=ORIGINAL_SPEED
		character_texture.albedo_color=Color(1.0, 1.0, 1.0, 1.0)

func apply_burn(time:float=5):
	if(current_effect==effect_type.SLOW):
		slow_timer.stop()
		slow_timer.timeout.emit()
	current_effect=effect_type.BURN

func cleanse():
	if(current_effect==effect_type.SLOW):
		slow_timer.stop()
		slow_timer.timeout.emit()
	elif(current_effect==effect_type.BURN):
		pass
	current_effect=effect_type.NORMAL
