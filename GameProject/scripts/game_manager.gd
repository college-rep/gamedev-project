extends Control


@export var arrow_scene: PackedScene

@onready var player = %CharacterBody3D
# Called when the node enters the scene tree for the first time.
@onready var timer=$Timer
func _ready() -> void:
	player.died.connect(_on_player_died)
	player.damaged.connect(_on_player_damaged)
	
	$TestEnvironment/Area3D.look_at(%CharacterBody3D.position,Vector3.UP)
	$TestEnvironment/Area3D.update_velocity()
	summon_air_projectile(player,2,1,3)
	test_function()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	
	if not player.is_on_floor():
		player.velocity += player.get_gravity() * delta
	player.move_and_slide()


func _on_collision_shape_3d_tree_entered(body: Node) -> void:
	print(body.name)

func point_to_player(node:Node3D)->void:
	node.look_at(%CharacterBody3D.position,Vector3.UP)
	if ("velocity" in node) and (node.has_method("update_velocity")):
		node.update_velocity()

func _on_player_died()->void:
	print("player died")
	get_tree().quit()
func _on_player_damaged(amount:float)->void:
	print(str(amount) + "damage taken")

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
	while true:
		timer.start(1)
		await timer.timeout
		summon_air_projectile(player,2,1,3)
