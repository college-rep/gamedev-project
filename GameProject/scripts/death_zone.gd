extends Area3D



func _on_body_entered(body: Node3D) -> void:
	if(body.has_signal("died")):
		#body.is_dead=true
		body.died.emit()
	else:
		body.queue_free()


func _on_area_entered(area: Area3D) -> void:
	pass
