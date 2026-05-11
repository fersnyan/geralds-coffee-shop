extends Area2D

func _ready():
	if not Global.upgrades["receita_erva_de_gato"]:
		$CollisionShape2D.disabled = true
		hide()
	original_scale = $Sprite2D.scale  # salva o tamanho atual

func _input_event(_viewport, event, _shape):
	if Global.broom_selected:
		return
	if event is InputEventMouseButton and event.pressed:
		if "erva_de_gato" not in Global.tray:
			Global.tray.append("erva_de_gato")
			get_tree().get_root().get_node("Cozinha/CanvasLayer").update_tray()
			$AudioStreamPlayer2D.play()
		else:
			print("Erva de gato já está na bandeja!")

var original_scale: Vector2

func _on_mouse_entered():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale * 1.1, 0.1)

func _on_mouse_exited():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale, 0.1)
