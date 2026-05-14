extends Area2D

const HOVER_SHADER = preload("res://Shader/ShaderContorno.gdshader")
const PLANT_HEALTHY = preload("res://Assets/Planta/planta.png")
const PLANT_DRY = preload("res://Assets/Planta/plantamorrendo.png")
const PLANT_DEAD = preload("res://Assets/Planta/vaso.png")
const WATER_ICON = preload("res://Assets/Planta/vaso.png")
const PRUNE_ICON = preload("res://Assets/Planta/alicate.png")

var original_scale: Vector2
var outline_material: ShaderMaterial
var action_menu: Node2D
var menu_open: bool = false

func _ready():
	$AudioStreamPlayer2D.stream = load("res://Assets/Audio/Regador.mp3")
	original_scale = $Sprite2D.scale
	outline_material = create_outline_material()
	create_action_menu()
	update_plant_texture()

func create_outline_material() -> ShaderMaterial:
	var shader_material = ShaderMaterial.new()
	shader_material.shader = HOVER_SHADER
	shader_material.set_shader_parameter("outline_width", 5.0)
	shader_material.set_shader_parameter("outline_color", Color.WHITE)
	return shader_material

func create_action_menu():
	action_menu = Node2D.new()
	action_menu.name = "ActionMenu"
	action_menu.visible = false
	add_child(action_menu)
	create_action_button("WaterButton", WATER_ICON, Vector2(940, 300), "_on_water_button_input")
	create_action_button("PruneButton", PRUNE_ICON, Vector2(1020, 300), "_on_prune_button_input")

func create_action_button(button_name: String, texture: Texture2D, local_position: Vector2, callback_name: StringName):
	var button = Area2D.new()
	button.name = button_name
	button.position = local_position
	button.input_event.connect(Callable(self, callback_name))
	action_menu.add_child(button)

	var sprite = Sprite2D.new()
	sprite.texture = texture
	sprite.scale = Vector2(0.12, 0.12)
	button.add_child(sprite)

	var shape = CollisionShape2D.new()
	var circle = CircleShape2D.new()
	circle.radius = 28
	shape.shape = circle
	button.add_child(shape)

func _process(_delta):
	update_plant_texture()

func update_plant_texture():
	var days_without_water = Global.day - Global.plant_last_watered_day
	if days_without_water >= 3:
		$Sprite2D.texture = PLANT_DEAD
	elif days_without_water >= 2:
		$Sprite2D.texture = PLANT_DRY
	else:
		$Sprite2D.texture = PLANT_HEALTHY

func _input_event(_viewport, event, _shape):
	if Global.broom_selected:
		return
	if event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		toggle_action_menu()

func toggle_action_menu():
	menu_open = not menu_open
	action_menu.visible = menu_open

func close_action_menu():
	menu_open = false
	action_menu.visible = false

func _on_water_button_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		water_plant()

func _on_prune_button_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()
		prune_plant()

func water_plant():
	Global.plant_last_watered_day = Global.day
	Global.plant_thirst = 0.0
	update_plant_texture()
	$AudioStreamPlayer2D.play()
	close_action_menu()
	print("Planta regada!")

func prune_plant():
	if Global.day - Global.plant_last_pruned_day < 2:
		print("A planta ainda nao esta pronta para podar.")
		close_action_menu()
		return
	Global.plant_last_pruned_day = Global.day
	Global.stock["erva_de_gato"] += 2
	close_action_menu()
	print("Planta podada! Estoque de erva de gato: ", Global.stock["erva_de_gato"])

func _on_mouse_entered():
	$Sprite2D.material = outline_material
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale * 1.1, 0.1)

func _on_mouse_exited():
	$Sprite2D.material = null
	var tween = create_tween()
	tween.tween_property($Sprite2D, "scale", original_scale, 0.1)
