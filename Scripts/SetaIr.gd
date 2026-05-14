extends Area2D

var original_scale: Vector2

func _ready():
	original_scale = $Sprite2D.scale

func _input_event(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		get_tree().current_scene.get_node("QueueManager").save_queue()
		$AudioStreamPlayer2D.play()
		await fade_out()
		get_tree().change_scene_to_file("res://Scenes/Cozinha.tscn")

func fade_out():
	var layer = CanvasLayer.new()
	var rect = ColorRect.new()
	rect.color = Color(0, 0, 0, 0)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.size = get_viewport().get_visible_rect().size
	layer.add_child(rect)
	get_tree().current_scene.add_child(layer)
	var tween = create_tween()
	tween.tween_property(rect, "color:a", 0.45, 0.18)
	await tween.finished

func _on_mouse_entered():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale * 1.1, 0.1)

func _on_mouse_exited():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale, 0.1)
