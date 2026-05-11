extends Area2D

var broom_cursor = preload("res://Assets/UI/vassoura.png")

func _input_event(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed:
		Global.broom_selected = not Global.broom_selected
		if Global.broom_selected:
			Input.set_custom_mouse_cursor(broom_cursor)
		else:
			Input.set_custom_mouse_cursor(null)
			
var original_scale: Vector2

func _ready():
	original_scale = $Sprite2D.scale  # salva o tamanho atual

func _on_mouse_entered():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale * 1.1, 0.1)

func _on_mouse_exited():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale, 0.1)
