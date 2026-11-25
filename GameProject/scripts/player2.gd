extends CharacterBody2D

signal take_damage(amnt)
signal die

#region Movement Constants
@export var run_speed: float = 200.0
@export var jump_velocity: float = -300.0
@export var wall_slide_speed: float = 50.0
@export var wall_jump_power: Vector2 = Vector2(300.0, -300.0)
@export var dash_speed: float = 600.0
@export var dash_time: float = 0.15
@export var gravity: float = 700.0
@export var coyote_time: float = 0.1
@export var jump_buffer_time: float = 0.1
@export var max_health: int = 100
#endregion

#region States and Timers
enum State { NORMAL, DASHING }
var current_state: int = State.NORMAL

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0

var is_dashing: bool = false
var dashesUsed:int = 0
var dash_direction: Vector2 = Vector2.ZERO
var dash_timer: float = 0.0

var health=max_health
var damageCounter=0
var damageTick=3
var dashDamage=20
var jumpDamage=10
#endregion

#region Input and Direction
var direction: float = 0.0
var facing_direction: float = 1.0
#endregion

@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
func _ready():
	# Make sure the gravity value is positive
	if gravity < 0:
		gravity = -gravity

func _physics_process(delta):
	# Handle state-specific logic
	match current_state:
		State.NORMAL:
			_handle_normal_movement(delta)
		State.DASHING:
			damageCounter+=1
			_handle_dashing(delta)
	# Apply gravity (if not dashing)
	if not is_dashing:
		velocity.y += gravity * delta
	#velocity.x = clamp(velocity.x, -run_speed, run_speed)
	# Check for collisions and move
	move_and_slide()
	if(damageCounter>damageTick):
		health-=1
		damageCounter=0
		take_damage.emit(1)
	if(health<1):
		#get_tree().reload_current_scene()
		die.emit()
		
	
# This is a helper function to determine if the player is against a wall.
func _is_against_wall() -> bool:
	return is_on_wall()

# Helper function to get the wall's normal for checking which direction the wall is.
func _get_wall_normal() -> Vector2:
	for i in range(get_slide_collision_count()):
		var collision = get_slide_collision(i)
		# The wall normal's x component tells us the wall's direction.
		if abs(collision.get_normal().x) > 0.5:
			return collision.get_normal()
	return Vector2.ZERO

func _handle_normal_movement(delta):
	# 1. Handle Horizontal Movement
	direction = Input.get_axis("d-left", "d-right")
	if direction != 0:
		#velocity.x = direction * run_speed
		velocity.x = move_toward(velocity.x, direction * run_speed, run_speed*delta*10)
		facing_direction = direction
		animated_sprite_2d.play("run")
		damageCounter+=1
	else:
		velocity.x = move_toward(velocity.x, 0, run_speed * delta * 5) # Deceleration
		animated_sprite_2d.play("idle")
		
	if(direction==1):
		animated_sprite_2d.flip_h=false
	elif(direction==-1):
		animated_sprite_2d.flip_h=true
	# 2. Coyote Time
	if is_on_floor():
		dashesUsed=0
		coyote_timer = coyote_time
	else:
		coyote_timer -= delta
		animated_sprite_2d.play("jump")

	# 3. Jump Buffer
	if Input.is_action_just_pressed("a"):
		jump_buffer_timer = jump_buffer_time
		health-=jumpDamage
		take_damage.emit(jumpDamage)
	else:
		jump_buffer_timer -= delta

	# 4. Handle Jumping
	if jump_buffer_timer > 0:
		if is_on_floor() or coyote_timer > 0:
			velocity.y = jump_velocity
			jump_buffer_timer = 0
			coyote_timer = 0

	# 5. Wall Sliding and Wall Jumping
	if not is_on_floor() and _is_against_wall():
		var wall_normal = _get_wall_normal()
		#var wall_direction = sign(wall_normal.x)

		## Wall Slide
		#velocity.y = min(velocity.y, wall_slide_speed)
#
		## Wall Jump
		#if Input.is_action_just_pressed("a"):
			## Set the velocity opposite to the wall's direction and up.
			#velocity.x = -wall_direction * wall_jump_power.x
			#velocity.y = wall_jump_power.y

	# 6. Dashing
	#if Input.is_action_just_pressed("x"):
		## Get the dash direction from input.
		#var dash_x = Input.get_axis("ui_left", "ui_right")
		#var dash_y = Input.get_axis("ui_up", "ui_down")
		#
		## If no input, dash in the facing direction.
		#if dash_x == 0 and dash_y == 0:
			#dash_direction = Vector2(facing_direction, 0)
		#else:
			#dash_direction = Vector2(dash_x, dash_y).normalized()
		#_start_dash()
	if Input.is_action_just_pressed("b"):
		die.emit()

func _handle_dashing(delta):
	dash_timer -= delta
	if dash_timer <= 0:
		# End the dash
		current_state = State.NORMAL
		is_dashing = false
		velocity = Vector2.ZERO # Reset velocity after dash to prevent a sudden jump.
	else:
		# Keep applying dash velocity
		velocity = dash_direction * dash_speed

func _start_dash():
	if(dashesUsed<1):
		health-=dashDamage
		take_damage.emit(dashDamage)
		current_state = State.DASHING
		is_dashing = true
		dash_timer = dash_time
		# Reset gravity during the dash.
		velocity.y = 0
		dashesUsed+=1
func take_dmg(amnt):
	if(health-amnt>max_health):
		health=max_health
		take_damage.emit(max_health-health)
	else:
		health-=amnt
		take_damage.emit(amnt)
		# You can add effects here, like a dash trail or a sound.
		# e.g., get_node("DashTrail").emitting = true
