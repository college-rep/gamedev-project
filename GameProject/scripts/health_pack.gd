extends Area3D

var heal_amount=20
@onready var heal_audio=$HealAudio

func _on_body_entered(body: Node3D) -> void:
	if body.name=="CharacterBody3D":
		body.take_damage(-heal_amount)
		heal_audio.play()
		queue_free()
