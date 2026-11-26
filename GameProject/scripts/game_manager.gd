extends Control


@export var arrow_scene: PackedScene

@onready var player = %CharacterBody3D
# Called when the node enters the scene tree for the first time.
@onready var timer=$Timer
@onready var timer2=$Timer2

@onready var health_label=$Label

var game_over=false
func _ready() -> void:
	player.died.connect(_on_player_died)
	player.damaged.connect(_on_player_damaged)
	summon_air_projectile(player,2,1,3)
	test_function()
	health_label.text=str(player.health)


func _physics_process(delta: float) -> void:
	if not player.is_on_floor():
		player.velocity += player.get_gravity() * delta
	player.move_and_slide()
	handle_vertical_rotation(delta)

func point_to_player(node:Node3D)->void:
	node.look_at(%CharacterBody3D.position,Vector3.UP)
	if ("velocity" in node) and (node.has_method("update_velocity")):
		node.update_velocity()

func _on_player_died()->void:
	print("player died")
	timer2.start(0.8)
	health_label.text=str(int(player.health))
	await timer.timeout
	get_tree().quit()
func _on_player_damaged(amount:float)->void:
	print(str(amount) + "damage taken")
	health_label.text=str(int(player.health))

func summon_air_projectile(body:Node3D,height:float,cell_size:int,grid_size:int=4)->void:
	var projectile=arrow_scene.instantiate()
	timer.start(1)
	await timer.timeout
	projectile.get_child(0).disabled=true
	projectile.damage=randi_range(2,4)*10
	print("projectile created with damage:"+str(projectile.damage))
	add_child(projectile)
	projectile.global_position=Vector3(body.global_position.x+randi_range(-grid_size,grid_size),height,body.global_position.z+randi_range(-grid_size,grid_size))
	point_to_player(projectile)
	projectile.get_child(0).disabled=false
func test_function()->void:
	print("start")
	while(not game_over):
		print("trueaaaaaaa")
		timer.start(1)
		await timer.timeout
		summon_air_projectile(player,3,1,3)
		
func handle_vertical_rotation(delta: float)->void:
	var input_cam_dir := Input.get_vector("right_stick_left", "right_stick_right", "right_stick_up", "right_stick_down")
	if(input_cam_dir.y<-0.2):
		$TestEnvironment/CharacterBody3D/Camera3D.rotation_degrees+=Vector3(1,0,0)
		$TestEnvironment/CharacterBody3D/Camera3D.position+=Vector3(0,1*delta,10*delta)
	if(input_cam_dir.y>0.2):
		$TestEnvironment/CharacterBody3D/Camera3D.rotation_degrees-=Vector3(1,0,0)
		$TestEnvironment/CharacterBody3D/Camera3D.position-=Vector3(0,1*delta,10*delta)
