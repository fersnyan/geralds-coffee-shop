extends Area2D

func _input_event(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed:
		if "bolo_morango" not in Global.tray:
			Global.tray.append("bolo_morango")
			get_tree().get_root().get_node("Loja/CanvasLayer").update_tray()
			$AudioStreamPlayer2D.play()
			print("Bandeja: ", Global.tray)
		else:
			print("Bolo já está na bandeja!")

var original_scale: Vector2

func _ready():
	original_scale = $Sprite2D.scale  # salva o tamanho atual

func _on_mouse_entered():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale * 1.1, 0.1)

func _on_mouse_exited():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale, 0.1)
