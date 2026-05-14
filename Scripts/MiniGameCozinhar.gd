extends Node2D

const RECEITA = {
	"manteiga": 4,
	"erva_de_gato": 2,
	"acucar": 4,
}

const ICONES_FRIGIDEIRA = {
	"manteiga": "res://Assets/Comida/Ingredientes/ManteigaCubo.png",
	"erva_de_gato": "res://Assets/Comida/icone_ervadegato.png",
	"acucar": "res://Assets/Comida/Ingredientes/GraoAcucar.png",
}

const ESPATULA_OUTLINE_SHADER = preload("res://Shader/ShaderContorno.gdshader")
const INGREDIENTE_AREA_SCALE = Vector2(0.45, 0.35)
const ESPATULA_HOVER_SCALE = 1.08

var ingredientes_colocados = {
	"manteiga": 0,
	"erva_de_gato": 0,
	"acucar": 0,
}

var cozinhando: bool = false
var pronto: bool = false
var pos_inicial_espatula: Vector2
var escala_inicial_espatula: Vector2
var centro_panela: Vector2
var tween_fogo: Tween
var tween_hover_espatula: Tween

func _ready():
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
	atualizar_receita()

func aplicar_contorno_espatula():
	var material = ShaderMaterial.new()
	material.shader = ESPATULA_OUTLINE_SHADER
	material.set_shader_parameter("outline_width", 2.0)
	material.set_shader_parameter("outline_color", Color.WHITE)
	$Espatula/Sprite2D.material = material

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

func _on_manteiga_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando:
		if ingredientes_colocados["manteiga"] < RECEITA["manteiga"]:
			ingredientes_colocados["manteiga"] += 1
			adicionar_na_frigideira("manteiga")
			atualizar_receita()

func _on_erva_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando:
		if ingredientes_colocados["erva_de_gato"] < RECEITA["erva_de_gato"]:
			ingredientes_colocados["erva_de_gato"] += 1
			adicionar_na_frigideira("erva_de_gato")
			atualizar_receita()

func _on_acucar_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando:
		if ingredientes_colocados["acucar"] < RECEITA["acucar"]:
			ingredientes_colocados["acucar"] += 1
			adicionar_na_frigideira("acucar")
			atualizar_receita()

func _on_espatula_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed and not cozinhando:
		if verificar_receita():
			iniciar_cozimento()
		else:
			receita_errada()

func verificar_receita() -> bool:
	for ingrediente in RECEITA:
		if ingredientes_colocados[ingrediente] != RECEITA[ingrediente]:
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

	finalizar()

func receita_errada():
	ingredientes_colocados = {"manteiga": 0, "erva_de_gato": 0, "acucar": 0}
	for child in $Frigideira/Ingredientes.get_children():
		child.queue_free()
	atualizar_receita()

func finalizar():
	if "erva_de_gato" in Global.tray:
		print("Erva de gato ja esta na bandeja!")
	elif not Global.add_to_tray("erva_de_gato"):
		print("Bandeja cheia!")
	get_tree().change_scene_to_file("res://Scenes/Cozinha.tscn")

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
