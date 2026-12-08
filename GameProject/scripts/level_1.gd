extends Node3D


@export var projectile_scene: PackedScene

@onready var platform_nodes=$PlatformNodes
@onready var difficulty_timer= $DifficultyTimer
@onready var spawn_timer= $SpawnTimer


var row_size=10
var type_list:Array[Array]=[
	[0,0,-1,1,0,0,-1,0,1,0],
	[0,0,-1,1,0,0,-1,0,1,0],
	[-1,-1,-1,1,2,1,0,2,1,2],
	[-1,-1,-1,-1,-1,-1,-1,-1,1,2]
]

var difficulty_index=0

var increase_difficulty_aux=5


var platform_speed=10
func _ready() -> void:
	generate()

func _physics_process(delta: float) -> void:
	pass

func generate():
	var aux=increase_difficulty_aux
	while(true):
		type_list[difficulty_index].shuffle()
		for i in range(row_size):
			var platform=projectile_scene.instantiate()
			if(type_list[difficulty_index][i]==-1):
				pass
			else:
				platform_nodes.add_child(platform)
				platform.position.x-=20
				platform.position.z-=5*(i-row_size/2)
				platform.set_type(type_list[difficulty_index][i])
				platform.move()
		spawn_timer.start(1)
		aux-=1
		if aux==0:
			aux=increase_difficulty_aux
			if(difficulty_index>=type_list.size()-1):
				pass
			else:
				difficulty_index+=1
		await spawn_timer.timeout
