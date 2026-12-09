extends Control


@export var arrow_scene: PackedScene
@export var level_scene: PackedScene

@onready var player = %CharacterBody3D
@onready var player_camera=player.get_node("Camera3D")
# Called when the node enters the scene tree for the first time.
@onready var timer=$Timer
@onready var timer2=$Timer2
@onready var main_audio=$AudioNodes/MainAudio
@onready var menu_audio=$AudioNodes/MenuAudio


@onready var level_1=$LevelNode/Level1
@onready var level_node=$LevelNode

@onready var menu=$Menu

var game_over=false
var in_menu=true
func _ready() -> void:
	player.died.connect(_on_player_died)
	player.damaged.connect(_on_player_damaged)
	menu.game_started.connect(_on_game_started)
	player.died.connect(menu._on_player_died)
	#summon_air_projectile(player,2,1,3)
	#test_function()
	$TestEnvironment.queue_free()
	level_1.player=player
	menu.health=player.health
	level_1.process_mode = Node.PROCESS_MODE_DISABLED
	player.process_mode = Node.PROCESS_MODE_DISABLED


func _physics_process(delta: float) -> void:
	pass
	#handle_rotation(delta)
	if(in_menu):
		main_audio.stop()
		if(not menu_audio.playing):
			menu_audio.play()
	else:
		menu_audio.stop()
		if(not main_audio.playing):
			main_audio.play()

func point_to_player(node:Node3D)->void:
	node.look_at(%CharacterBody3D.position,Vector3.UP)
	if ("velocity" in node) and (node.has_method("update_velocity")):
		node.update_velocity()

func _on_player_died()->void:
	print("player died")
	if(not player.is_dead):
		in_menu=true
		print("oi")
		player.is_dead=true
		timer2.start(0.8)
		menu.health=int(player.health)
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		level_1.process_mode = Node.PROCESS_MODE_DISABLED
		player.position=Vector3(0,6,0)
		player.process_mode = Node.PROCESS_MODE_DISABLED
		await timer.timeout
		
func _on_player_damaged(amount:float)->void:
	print(str(amount) + "damage taken")
	menu.health=int(player.health)
	menu.health=player.health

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
	projectile.update_velocity(10)
	projectile.get_child(0).disabled=false
func test_function()->void:
	print("start")
	while(not game_over):
		print("trueaaaaaaa")
		timer.start(1)
		await timer.timeout
		summon_air_projectile(player,3,1,3)
		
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

func _on_game_started()->void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	level_1.process_mode = Node.PROCESS_MODE_INHERIT
	player.process_mode = Node.PROCESS_MODE_INHERIT
	player.health=player.MAX_HEALTH
	player.damaged.emit(10)
	player.is_dead=false
	player.position=Vector3(0,6,0)
	player.velocity=Vector3.ZERO
	player.cleanse()
	level_1.queue_free()
	var level =level_scene.instantiate()
	level_1=level
	level_1.player=player
	level_node.add_child(level_1)
	in_menu=false
