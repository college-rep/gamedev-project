extends CharacterBody3D

signal died
signal damaged(amount:float)
signal power_up

const SPEED = 5.0
const JUMP_VELOCITY = 5.5
const MAX_HEALTH=100
#
@onready var animation_player=$Rogue_Hooded/Rig_Medium/AnimationPlayer

var health:float=MAX_HEALTH



func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		animation_player.play("Rogue/Jump_Full_Short")
		#print(animation_player)

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("left_stick_left", "left_stick_right", "left_stick_up", "left_stick_down")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
		animation_player.play("Rogue/Running_A")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	move_and_slide()
func take_damage(amount)->void:
	if((health-amount)<0):
		died.emit()
	else:
		health-=amount
		damaged.emit(amount)

func handle_animation()->void:
	pass
