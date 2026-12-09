extends Node3D

@onready var number=0

@onready var label=$Label3D
@onready var animation_player=$AnimationPlayer

func start(num:int):
	label.text=str(num)
	if(num>0):
		label.modulate=Color.GREEN
	else:
		label.modulate=Color.RED
	animation_player.play("show")
	await animation_player.animation_finished
	queue_free()
