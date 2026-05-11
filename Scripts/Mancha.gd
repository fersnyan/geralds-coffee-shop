extends Area2D

func _input_event(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed:
		if Global.broom_selected:
			get_tree().get_root().get_node("Loja/Vassoura").get_node("AudioStreamPlayer2D").play()
			queue_free()
