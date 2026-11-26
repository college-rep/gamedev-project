extends CharacterBody3D

signal died
signal damaged(amount:float)
signal power_up

const SPEED = 8.0
const JUMP_VELOCITY = 15
const MAX_HEALTH=100
#
@onready var animation_player=$Rogue_Hooded/Rig_Medium/AnimationPlayer

var health:float=MAX_HEALTH
var direction=Vector3.ZERO


func _physics_process(delta: float) -> void:
	if(health==0):
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
		return
	handle_movement(delta)
	handle_animation()
	#move_and_slide()
func take_damage(amount)->void:
	if((health-amount)<0):
		health=0
		died.emit()
		animation_player.play("Rogue/Death_A")
	else:
		health-=amount
		damaged.emit(amount)
		animation_player.play("Rogue/Hit_B")

func handle_movement(delta: float)->void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	# Handle jump.
	if Input.is_action_just_pressed("a") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		animation_player.play("Rogue/Jump_Full_Short")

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
	var input_cam_dir := Input.get_vector("right_stick_left", "right_stick_right", "right_stick_up", "right_stick_down")
	#print(int(input_cam_dir.x)%1)
	#print(-1%1)
	#print(input_cam_dir.x)
	#print(input_cam_dir.y)
	if(input_cam_dir.x<0):
		rotation_degrees+=Vector3(0,3,0)
	if(input_cam_dir.x>0):
		rotation_degrees-=Vector3(0,3,0)
func handle_animation()->void:
	#if not is_on_floor():
	if(health==0):
		return
	elif animation_player.current_animation=="Rogue/Jump_Full_Short":
		pass
	elif animation_player.current_animation=="Rogue/Hit_B":
		pass
	else:
		if direction:
			animation_player.play("Rogue/Running_A")
		else:
			animation_player.play("Rogue/Idle_B")
#
