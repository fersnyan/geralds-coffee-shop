extends Area2D

const HOVER_SHADER = preload("res://Shader/ShaderContorno.gdshader")

var original_scale: Vector2
var outline_material: ShaderMaterial

func _ready():
	if not Global.upgrades["receita_erva_de_gato"]:
		$CollisionShape2D.disabled = true
		hide()
	original_scale = $Sprite2D.scale
	outline_material = create_outline_material()

func create_outline_material() -> ShaderMaterial:
	var shader_material = ShaderMaterial.new()
	shader_material.shader = HOVER_SHADER
	shader_material.set_shader_parameter("outline_width", 2.0)
	shader_material.set_shader_parameter("outline_color", Color.WHITE)
	return shader_material

func _input_event(_viewport, event, _shape):
	if Global.broom_selected:
		return
	if event is InputEventMouseButton and event.pressed:
		if "erva_de_gato" not in Global.tray:
			if not Global.add_to_tray("erva_de_gato"):
				print("Bandeja cheia!")
				return
			get_tree().get_root().get_node("Cozinha/CanvasLayer").update_tray()
			$AudioStreamPlayer2D.play()
		else:
			print("Erva de gato ja esta na bandeja!")

func _on_mouse_entered():
	$Sprite2D.material = outline_material
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale * 1.1, 0.1)

func _on_mouse_exited():
	$Sprite2D.material = null
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale, 0.1)
