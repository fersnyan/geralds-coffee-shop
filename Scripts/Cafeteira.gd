extends Area2D

var original_scale: Vector2

func _ready():
	original_scale = $Sprite2D.scale

func _input_event(_viewport, event, _shape):
	if Global.broom_selected:
		return
	if event is InputEventMouseButton and event.pressed:
		if "espresso" not in Global.tray:
			Global.tray.append("espresso")
			get_tree().get_root().get_node("Loja/CanvasLayer").update_tray()
			$AudioStreamPlayer2D.play()
			$Vapor.restart()
			$Vapor.emitting = true
			print("Vapor emitting: ", $Vapor.emitting)
		else:
			print("Espresso já está na bandeja!")

func _on_mouse_entered():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale * 1.1, 0.1)

func _on_mouse_exited():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale, 0.1)
