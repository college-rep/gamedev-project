extends Area3D

var heal_amount=20

func _on_body_entered(body: Node3D) -> void:
	if body.name=="CharacterBody3D":
		body.take_damage(-heal_amount)
		queue_free()
