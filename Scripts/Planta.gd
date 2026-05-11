extends Area2D

@export var thirst_rate: float = 2.0  # sede por segundo

func _ready():
	$AudioStreamPlayer2D.stream = load("res://Assets/Audio/Regador.mp3")
	original_scale = $Sprite2D.scale  # salva o tamanho atual
	
func _process(_delta):
	Global.plant_thirst += thirst_rate * _delta
	if Global.plant_thirst >= 100:
		$Sprite2D.texture = load("res://Assets/Planta/vaso.png")
	elif Global.plant_thirst >= 50:
		$Sprite2D.texture = load("res://Assets/Planta/plantamorrendo.png")
	else:
		$Sprite2D.texture = load("res://Assets/Planta/planta.png")

func _input_event(_viewport, event, _shape):
	if Global.broom_selected:
		return
	if event is InputEventMouseButton and event.pressed:
		Global.plant_thirst = 0.0
		$Sprite2D.texture = load("res://Assets/Planta/planta.png")
		$AudioStreamPlayer2D.play()
		print("Planta regada!")

var original_scale: Vector2

func _on_mouse_entered():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale * 1.1, 0.1)

func _on_mouse_exited():
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale, 0.1)
