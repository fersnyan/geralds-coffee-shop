extends Node2D

const RECEITA = {
	"manteiga": 4,
	"erva_de_gato": 2,
	"acucar": 4,
}

const RECEITA_COOKIE = {
	"flour": 4,
	"egg": 4,
	"milk": 4,
}

const ICONES_FRIGIDEIRA = {
	"manteiga": "res://Assets/Comida/Ingredientes/ManteigaCubo.png",
	"erva_de_gato": "res://Assets/Comida/icone_ervadegato.png",
	"acucar": "res://Assets/Comida/Ingredientes/GraoAcucar.png",
}

const ICONES_BOWL = {
	"flour": "res://Assets/Comida/Ingredientes/flour.png",
	"egg": "res://Assets/Comida/Ingredientes/egg.png",
	"milk": "res://Assets/Comida/Ingredientes/milk.png",
}

const ESPATULA_OUTLINE_SHADER = preload("res://Shader/ShaderContorno.gdshader")
const FEEDBACK_FONT = preload("res://Assets/Fonts/PressStart2P-Regular.ttf")
const INGREDIENTE_AREA_SCALE = Vector2(0.45, 0.35)
const ESPATULA_HOVER_SCALE = 1.08
const COOKING_STATION_CAMERA_POSITION = Vector2(576, 324)
const COOKIE_STATION_CAMERA_POSITION = Vector2(-576, 324)
const INGREDIENT_SLOT_SIZE = Vector2(64, 64)
const INGREDIENT_SLOT_HOVER_SCALE = 1.08
const INGREDIENT_SLOT_POSITIONS = {
	"acucar": Vector2(879, 180),
	"erva_de_gato": Vector2(962, 180),
	"manteiga": Vector2(1045, 180),
	"flour": Vector2(-273, 180),
	"egg": Vector2(-190, 180),
	"milk": Vector2(-107, 180),
}
const INGREDIENT_ICON_SCALES = {
	"acucar": Vector2(0.13, 0.13),
	"erva_de_gato": Vector2(1.0, 1.0),
	"manteiga": Vector2(0.12, 0.12),
	"flour": Vector2(0.12734371, 0.12734371),
	"egg": Vector2(0.13886714, 0.13886714),
	"milk": Vector2(0.11171874, 0.11171874),
}

var ingredientes_colocados = {
	"manteiga": 0,
	"erva_de_gato": 0,
	"acucar": 0,
}

var ingredientes_cookie_colocados = {
	"flour": 0,
	"egg": 0,
	"milk": 0,
}

var cozinhando: bool = false
var pronto: bool = false
var pos_inicial_espatula: Vector2
var escala_inicial_espatula: Vector2
var centro_panela: Vector2
var tween_fogo: Tween
var tween_hover_espatula: Tween
var tween_camera: Tween
var ingrediente_original_scales: Dictionary = {}
var ingrediente_hover_tweens: Dictionary = {}
var etapa_atual: String = "manteiga"
var catnip_butter_ready: bool = false
var cookie_finalizado: bool = false

func _ready():
	$Camera2D.position = COOKING_STATION_CAMERA_POSITION
	$BotaoX.connect("input_event", _on_botao_x_input)
	$Espatula.connect("input_event", _on_espatula_input)
	$Espatula.connect("mouse_entered", _on_espatula_mouse_entered)
	$Espatula.connect("mouse_exited", _on_espatula_mouse_exited)
	pos_inicial_espatula = $Espatula.position
	escala_inicial_espatula = $Espatula/Sprite2D.scale
	centro_panela = get_centro_frigideira_global()
	aplicar_contorno_espatula()
	$Frigideira/PointLight2D.energy = 0
	$PainelIngredientes/Manteiga.connect("input_event", _on_manteiga_input)
	$PainelIngredientes/ErvaDeGato.connect("input_event", _on_erva_input)
	$PainelIngredientes/Acucar.connect("input_event", _on_acucar_input)
	$PainelIngredientesCookie/Flour.connect("input_event", _on_flour_input)
	$PainelIngredientesCookie/Egg.connect("input_event", _on_egg_input)
	$PainelIngredientesCookie/Milk.connect("input_event", _on_milk_input)
	setup_ingredient_slots()
	atualizar_receita()
	atualizar_receita_cookie()

func aplicar_contorno_espatula():
	var shader_material = ShaderMaterial.new()
	shader_material.shader = ESPATULA_OUTLINE_SHADER
	shader_material.set_shader_parameter("outline_width", 2.0)
	shader_material.set_shader_parameter("outline_color", Color.WHITE)
	$Espatula/Sprite2D.material = shader_material

func get_centro_frigideira_local() -> Vector2:
	return $Frigideira/CollisionShape2D.position

func get_centro_frigideira_global() -> Vector2:
	return $Frigideira.position + get_centro_frigideira_local()

func get_raio_frigideira() -> float:
	var shape = $Frigideira/CollisionShape2D.shape
	if shape is CircleShape2D:
		return shape.radius
	if shape is RectangleShape2D:
		return min(shape.size.x, shape.size.y) * 0.5
	return 120.0

func get_posicao_ingrediente() -> Vector2:
	var angle = randf_range(0.0, TAU)
	var distance = sqrt(randf()) * get_raio_frigideira()
	var offset = Vector2(cos(angle), sin(angle)) * distance
	offset *= INGREDIENTE_AREA_SCALE
	return get_centro_frigideira_local() + offset

func get_centro_bowl_local() -> Vector2:
	if not has_node("Bowl/CollisionShape2D"):
		return Vector2.ZERO
	return $Bowl/CollisionShape2D.position

func get_centro_bowl_global() -> Vector2:
	if not has_node("Bowl"):
		return Vector2.ZERO
	return $Bowl.position + get_centro_bowl_local()

func get_raio_bowl() -> float:
	if not has_node("Bowl/CollisionShape2D"):
		return 120.0
	var shape = $Bowl/CollisionShape2D.shape
	if shape is CircleShape2D:
		return shape.radius
	if shape is RectangleShape2D:
		return min(shape.size.x, shape.size.y) * 0.5
	return 120.0

func get_posicao_ingrediente_bowl() -> Vector2:
	var angle = randf_range(0.0, TAU)
	var distance = sqrt(randf()) * get_raio_bowl()
	var offset = Vector2(cos(angle), sin(angle)) * distance
	offset *= INGREDIENTE_AREA_SCALE
	return get_centro_bowl_local() + offset

func setup_ingredient_slots():
	configurar_slot_ingrediente($PainelIngredientes/Acucar, "acucar")
	configurar_slot_ingrediente($PainelIngredientes/ErvaDeGato, "erva_de_gato")
	configurar_slot_ingrediente($PainelIngredientes/Manteiga, "manteiga")
	configurar_slot_ingrediente($PainelIngredientesCookie/Flour, "flour")
	configurar_slot_ingrediente($PainelIngredientesCookie/Egg, "egg")
	configurar_slot_ingrediente($PainelIngredientesCookie/Milk, "milk")

func configurar_slot_ingrediente(slot: Area2D, ingrediente: String):
	slot.position = INGREDIENT_SLOT_POSITIONS[ingrediente]
	slot.mouse_entered.connect(_on_ingrediente_mouse_entered.bind(slot))
	slot.mouse_exited.connect(_on_ingrediente_mouse_exited.bind(slot))
	criar_fundo_slot(slot)

	var sprite = slot.get_node("Sprite2D")
	sprite.position = Vector2.ZERO
	sprite.scale = INGREDIENT_ICON_SCALES[ingrediente]
	sprite.z_index = 1
	ingrediente_original_scales[slot] = sprite.scale

	var collision = slot.get_node("CollisionShape2D")
	collision.position = Vector2.ZERO
	var shape = CircleShape2D.new()
	shape.radius = INGREDIENT_SLOT_SIZE.x * 0.5
	collision.shape = shape

func criar_fundo_slot(slot: Area2D):
	var fundo: Panel
	if slot.has_node("SlotBackground"):
		fundo = slot.get_node("SlotBackground") as Panel
	else:
		fundo = Panel.new()
		fundo.name = "SlotBackground"
		fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot.add_child(fundo)
		slot.move_child(fundo, 0)

	fundo.position = -INGREDIENT_SLOT_SIZE * 0.5
	fundo.size = INGREDIENT_SLOT_SIZE
	fundo.pivot_offset = INGREDIENT_SLOT_SIZE * 0.5
	fundo.modulate = Color(1, 1, 1, 0.92)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.40, 0.22, 0.15, 0.9)
	style.border_color = Color(1.0, 0.93, 0.78, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	fundo.add_theme_stylebox_override("panel", style)

func _on_ingrediente_mouse_entered(slot: Area2D):
	if cozinhando:
		return
	animar_slot_ingrediente(slot, true)

func _on_ingrediente_mouse_exited(slot: Area2D):
	animar_slot_ingrediente(slot, false)

func animar_slot_ingrediente(slot: Area2D, hover: bool):
	if ingrediente_hover_tweens.has(slot) and ingrediente_hover_tweens[slot]:
		ingrediente_hover_tweens[slot].kill()
	var sprite = slot.get_node("Sprite2D")
	var fundo = slot.get_node("SlotBackground")
	var escala_base = ingrediente_original_scales.get(slot, sprite.scale)
	var tween = create_tween()
	ingrediente_hover_tweens[slot] = tween
	tween.set_parallel(true)
	tween.tween_property(sprite, "scale", escala_base * (INGREDIENT_SLOT_HOVER_SCALE if hover else 1.0), 0.1)
	tween.tween_property(fundo, "scale", Vector2.ONE * (1.06 if hover else 1.0), 0.1)
	tween.tween_property(fundo, "modulate", Color(1, 1, 1, 1.0 if hover else 0.92), 0.1)

func animar_clique_ingrediente(slot: Area2D):
	if ingrediente_hover_tweens.has(slot) and ingrediente_hover_tweens[slot]:
		ingrediente_hover_tweens[slot].kill()
	var sprite = slot.get_node("Sprite2D")
	var fundo = slot.get_node("SlotBackground")
	var escala_base = ingrediente_original_scales.get(slot, sprite.scale)
	var tween = create_tween()
	ingrediente_hover_tweens[slot] = tween
	tween.tween_property(sprite, "scale", escala_base * 0.92, 0.05)
	tween.parallel().tween_property(fundo, "scale", Vector2.ONE * 0.94, 0.05)
	tween.tween_property(sprite, "scale", escala_base * INGREDIENT_SLOT_HOVER_SCALE, 0.08)
	tween.parallel().tween_property(fundo, "scale", Vector2.ONE * 1.06, 0.08)

func atualizar_receita():
	$PainelReceita/ReceitaLabel.text = (
		"Manteiga de Erva de Gato\n\n" +
		"Manteiga: " + str(ingredientes_colocados["manteiga"]) + "/4\n" +
		"Erva de Gato: " + str(ingredientes_colocados["erva_de_gato"]) + "/2\n" +
		"Açúcar: " + str(ingredientes_colocados["acucar"]) + "/4"
	)

func adicionar_na_frigideira(ingrediente: String):
	var quantidade = 1
	if ingrediente == "acucar":
		quantidade = 10
	for i in quantidade:
		var sprite = Sprite2D.new()
		sprite.texture = load(ICONES_FRIGIDEIRA[ingrediente])
		sprite.position = get_posicao_ingrediente()
		sprite.scale = Vector2(0.3, 0.3)
		$Frigideira/Ingredientes.add_child(sprite)

func atualizar_receita_cookie():
	$PainelReceitaCookie/ReceitaLabel.text = (
		"Cookie with Catnip Butter\n\n" +
		"Flour: " + str(ingredientes_cookie_colocados["flour"]) + "/4\n" +
		"Egg: " + str(ingredientes_cookie_colocados["egg"]) + "/4\n" +
		"Milk: " + str(ingredientes_cookie_colocados["milk"]) + "/4"
	)

func adicionar_no_bowl(ingrediente: String):
	var quantidade = 1
	if ingrediente == "flour" or ingrediente == "milk":
		quantidade = 8
	for i in quantidade:
		var sprite = Sprite2D.new()
		sprite.texture = load(ICONES_BOWL[ingrediente])
		sprite.position = get_posicao_ingrediente_bowl()
		sprite.scale = Vector2(0.22, 0.22)
		$Bowl/Ingredientes.add_child(sprite)

func _on_manteiga_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando and etapa_atual == "manteiga":
		if ingredientes_colocados["manteiga"] < RECEITA["manteiga"]:
			animar_clique_ingrediente($PainelIngredientes/Manteiga)
			ingredientes_colocados["manteiga"] += 1
			adicionar_na_frigideira("manteiga")
			atualizar_receita()

func _on_erva_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando and etapa_atual == "manteiga":
		if ingredientes_colocados["erva_de_gato"] < RECEITA["erva_de_gato"]:
			animar_clique_ingrediente($PainelIngredientes/ErvaDeGato)
			ingredientes_colocados["erva_de_gato"] += 1
			adicionar_na_frigideira("erva_de_gato")
			atualizar_receita()

func _on_acucar_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando and etapa_atual == "manteiga":
		if ingredientes_colocados["acucar"] < RECEITA["acucar"]:
			animar_clique_ingrediente($PainelIngredientes/Acucar)
			ingredientes_colocados["acucar"] += 1
			adicionar_na_frigideira("acucar")
			atualizar_receita()

func _on_flour_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando and etapa_atual == "cookie":
		if ingredientes_cookie_colocados["flour"] < RECEITA_COOKIE["flour"]:
			animar_clique_ingrediente($PainelIngredientesCookie/Flour)
			ingredientes_cookie_colocados["flour"] += 1
			adicionar_no_bowl("flour")
			atualizar_receita_cookie()
			if verificar_cookie_pronto():
				await finalizar_cookie()

func _on_egg_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando and etapa_atual == "cookie":
		if ingredientes_cookie_colocados["egg"] < RECEITA_COOKIE["egg"]:
			animar_clique_ingrediente($PainelIngredientesCookie/Egg)
			ingredientes_cookie_colocados["egg"] += 1
			adicionar_no_bowl("egg")
			atualizar_receita_cookie()
			if verificar_cookie_pronto():
				await finalizar_cookie()

func _on_milk_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando and etapa_atual == "cookie":
		if ingredientes_cookie_colocados["milk"] < RECEITA_COOKIE["milk"]:
			animar_clique_ingrediente($PainelIngredientesCookie/Milk)
			ingredientes_cookie_colocados["milk"] += 1
			adicionar_no_bowl("milk")
			atualizar_receita_cookie()
			if verificar_cookie_pronto():
				await finalizar_cookie()

func _on_espatula_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando and etapa_atual == "manteiga":
		if verificar_receita():
			iniciar_cozimento()
		else:
			receita_errada()

func verificar_receita() -> bool:
	for ingrediente in RECEITA:
		if ingredientes_colocados[ingrediente] != RECEITA[ingrediente]:
			return false
	return true

func verificar_receita_cookie() -> bool:
	for ingrediente in RECEITA_COOKIE:
		if ingredientes_cookie_colocados[ingrediente] != RECEITA_COOKIE[ingrediente]:
			return false
	return true

func iniciar_cozimento():
	cozinhando = true
	_on_espatula_mouse_exited()

	# liga o fogo pulsando
	$Frigideira/PointLight2D.energy = 4.5
	tween_fogo = create_tween()
	tween_fogo.set_loops()
	tween_fogo.tween_property($Frigideira/PointLight2D, "energy", 5.2, 0.2)
	tween_fogo.tween_property($Frigideira/PointLight2D, "energy", 4.0, 0.2)

	# animação da espátula
	var tween = create_tween()
	tween.tween_property($Espatula, "rotation", deg_to_rad(-20), 0.2)
	tween.tween_property($Espatula, "position", centro_panela, 0.4).set_trans(Tween.TRANS_SINE)
	for i in range(3):
		tween.tween_property($Espatula, "position", centro_panela + Vector2(20, 0), 0.15)
		tween.tween_property($Espatula, "position", centro_panela + Vector2(0, 20), 0.15)
		tween.tween_property($Espatula, "position", centro_panela + Vector2(-20, 0), 0.15)
		tween.tween_property($Espatula, "position", centro_panela + Vector2(0, -20), 0.15)
	tween.tween_property($Espatula, "position", pos_inicial_espatula, 0.4).set_trans(Tween.TRANS_SINE)
	tween.tween_property($Espatula, "rotation", 0.0, 0.2)

	await tween.finished

	# apaga o fogo
	tween_fogo.kill()
	$Frigideira/PointLight2D.energy = 0

	await finalizar()

func receita_errada():
	ingredientes_colocados = {"manteiga": 0, "erva_de_gato": 0, "acucar": 0}
	for child in $Frigideira/Ingredientes.get_children():
		child.queue_free()
	atualizar_receita()

func finalizar():
	catnip_butter_ready = true
	etapa_atual = "transicao"
	cozinhando = false
	await mostrar_feedback("Catnip Butter Ready!", COOKING_STATION_CAMERA_POSITION + Vector2(-220, -220))
	await mover_camera_para_bancada_cookie()
	etapa_atual = "cookie"
	await mostrar_feedback("Make the cookie dough!", COOKIE_STATION_CAMERA_POSITION + Vector2(-220, -220))

func verificar_cookie_pronto() -> bool:
	if cookie_finalizado:
		return false
	return verificar_receita_cookie() and catnip_butter_ready

func finalizar_cookie():
	cookie_finalizado = true
	etapa_atual = "finalizando"
	await mostrar_feedback("Catnip Butter Added!", COOKIE_STATION_CAMERA_POSITION + Vector2(-220, -220))
	await mostrar_feedback("Cookie Ready!", COOKIE_STATION_CAMERA_POSITION + Vector2(-170, -220))
	if not Global.add_to_tray("cookie"):
		cookie_finalizado = false
		etapa_atual = "cookie"
		await mostrar_feedback("Bandeja cheia!", COOKIE_STATION_CAMERA_POSITION + Vector2(-150, -220))
		return
	get_tree().change_scene_to_file("res://Scenes/Cozinha.tscn")

func mostrar_feedback(texto: String, posicao: Vector2):
	var label = Label.new()
	label.text = texto
	label.position = posicao
	label.z_index = 20
	label.modulate = Color(1, 1, 1, 0)
	label.add_theme_font_override("font", FEEDBACK_FONT)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(0.42, 0.25, 0.2, 1))
	add_child(label)
	var tween = create_tween()
	tween.tween_property(label, "modulate:a", 1.0, 0.18)
	tween.parallel().tween_property(label, "position:y", posicao.y - 12, 0.18)
	tween.tween_interval(0.65)
	tween.tween_property(label, "modulate:a", 0.0, 0.22)
	await tween.finished
	label.queue_free()

func mover_camera_para_bancada_cookie():
	if tween_camera:
		tween_camera.kill()
	tween_camera = create_tween()
	tween_camera.tween_property($Camera2D, "position", COOKIE_STATION_CAMERA_POSITION, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween_camera.finished

func mover_camera_para_frigideira():
	if tween_camera:
		tween_camera.kill()
	tween_camera = create_tween()
	tween_camera.tween_property($Camera2D, "position", COOKING_STATION_CAMERA_POSITION, 0.65).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween_camera.finished

func _on_botao_x_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed:
		get_tree().change_scene_to_file("res://Scenes/Cozinha.tscn")

func _on_espatula_mouse_entered():
	if cozinhando:
		return
	if tween_hover_espatula:
		tween_hover_espatula.kill()
	tween_hover_espatula = create_tween()
	tween_hover_espatula.tween_property($Espatula/Sprite2D, "scale", escala_inicial_espatula * ESPATULA_HOVER_SCALE, 0.1)

func _on_espatula_mouse_exited():
	if tween_hover_espatula:
		tween_hover_espatula.kill()
	tween_hover_espatula = create_tween()
	tween_hover_espatula.tween_property($Espatula/Sprite2D, "scale", escala_inicial_espatula, 0.1)
