extends Node3D


@export var platform_scene: PackedScene
@export var shooter_scene: PackedScene

@onready var player:Node3D

@onready var platform_nodes=$PlatformNodes
@onready var shooter_nodes=$ShooterNodes

@onready var difficulty_timer= $DifficultyTimer
@onready var spawn_timer= $SpawnTimer


var row_size=8
var type_list:Array[Array]=[
	[-1,-1,0,0,0,1,1,2,3,4],
	[-1,-1,0,0,1,1,1,2,3,4],
	[-1,-1,0,0,1,1,2,2,3,4],
	[-1,-1,0,1,1,1,2,2,3,4],
	[-1,-1,1,1,1,1,2,2,3,4],
	[-1,-1,1,1,1,1,2,2,3,4],
	[-1,-1,1,1,2,2,2,3,3,4]
]

var difficulty_index=0

var increase_difficulty_aux=5

var increase_shooter_aux=5

var platform_speed:float=5.0
var projectile_speed:float=10.0

func _ready() -> void:
	
	generate()
	generate_shooter_loop()

func _physics_process(delta: float) -> void:
	pass

func generate():
	var aux=increase_difficulty_aux
	var shooter_aux
	while(true):
		type_list[difficulty_index].shuffle()
		
		for i in range(row_size):
			var platform=platform_scene.instantiate()
			if(type_list[difficulty_index][i]==-1):
				pass
			else:
				platform.position.x-=20
				platform.position.z-=5*(i-row_size/2)
				
				if(difficulty_index<5):
					platform.scale*=(1+(0.1*(10-difficulty_index)))
				platform_nodes.add_child(platform)
				platform.set_type(type_list[difficulty_index][i])
				platform.movement_speed=platform_speed
				platform.move()
		aux-=1
		if aux==0:
			aux=increase_difficulty_aux
			if(difficulty_index>=type_list.size()-1):
				pass
			else:
				difficulty_index+=1
				platform_speed+=1.0
				set_platform_speed(platform_speed)
		spawn_timer.start(1)
		await spawn_timer.timeout

func generate_shooter_loop():
	#difficulty_timer.start(3)
	var max_shooters=10
	var current_shooter_count=0
	
	var increase_speed_aux=1
	var speed_aux=0
	difficulty_timer.start(0.2)
	await difficulty_timer.timeout
	while(max_shooters>current_shooter_count):
		
		if(max_shooters>current_shooter_count):
			var shooter=shooter_scene.instantiate()
			shooter.position.z-=current_shooter_count*5
			shooter.mode=1
			shooter.target=player
			shooter.projectile_velocity= projectile_speed
			shooter_nodes.add_child(shooter)
			shooter.start_shooting_loop(player)
			current_shooter_count+=1
			
			speed_aux=(speed_aux+1)%increase_speed_aux
		if(speed_aux==0):
			projectile_speed+=5.0
			set_projectile_speed(projectile_speed)
		difficulty_timer.start(2)
		await difficulty_timer.timeout
		
func set_platform_speed(platform_speed:int):
	for children in platform_nodes.get_children():
		children.movement_speed=platform_speed

func set_projectile_speed(platform_speed:float):
	for children in shooter_nodes.get_children():
		if(children.has_method("shoot")):
			children.projectile_velocity=projectile_speed
