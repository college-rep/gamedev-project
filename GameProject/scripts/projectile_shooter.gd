extends Node3D

@export var projectile_scene: PackedScene
@export var damage=20
@export var mode=0
@export var active=true
@export var interval:float=1.0

var velocity=1
var forward_direction:Vector3=Vector3.UP

func _ready() -> void:
	if(active):
		print("hello")
		start_shooting_loop()

func _physics_process(delta: float) -> void:
	pass

func start_shooting_loop()->void:
	while(active):
		shoot()
		$Timer.start(self.interval)
		await $Timer.timeout
func shoot()->void:
	var projectile=projectile_scene.instantiate()
	projectile.get_child(0).disabled=true
	projectile.damage=damage
	projectile.position=Vector3(0,0,1)
	add_child(projectile)
	projectile.get_child(0).disabled=false
	projectile.velocity=global_transform.basis.z.normalized()

func shoot_at(body:Node3D)->void:
	pass

func start()->void:
	pass
