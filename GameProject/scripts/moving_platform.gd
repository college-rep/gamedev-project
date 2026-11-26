extends Node3D


@onready var animation_player=$moving_platform/AnimationPlayer
@onready var current_animation="horizontal_movement"
@export var animation_index=0
@onready var animation_list=["horizontal_movement","vertical_movement"]
# Called when the node enters the scene tree for the first time.
func _ready() -> void: 
	current_animation=animation_list[animation_index]
	animation_player.autoplay=current_animation

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if(not animation_player.is_playing()):
		animation_player.play(current_animation)
