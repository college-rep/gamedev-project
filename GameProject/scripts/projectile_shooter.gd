extends Node3D

@export var projectile_scene: PackedScene
@export var damage=20
@export var mode=0
@export var active=true
@export var interval:float=2.0

var target:Node3D
var projectile_velocity=10.0
var forward_direction:Vector3=Vector3.UP

func _ready() -> void:
	target=%CharacterBody3D
	if(active):
		start_shooting_loop()

func _physics_process(delta: float) -> void:
	if(mode==1 and target!=null):
		look_at(target.global_position)

func start_shooting_loop(body:Node3D=null)->void:
	while(active):
		if(mode==0):
			shoot()
		elif(mode==1):
			if(target==null):
				print("target is null")
				shoot()
			else:
				shoot_at(target)
		$Timer.start(self.interval)
		await $Timer.timeout
func shoot()->void:
	var projectile=projectile_scene.instantiate()
	projectile.get_child(0).disabled=true
	projectile.damage=damage
	projectile.position=global_position-global_transform.basis.z.normalized()
	get_parent().add_child.call_deferred(projectile)
	projectile.velocity=-global_transform.basis.z.normalized()*projectile_velocity
	projectile.get_child(0).disabled=false

func shoot_at(body:Node3D)->void:
	#look_at(body.global_position)
	shoot()
func start()->void:
	pass
