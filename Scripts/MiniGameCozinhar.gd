extends Node2D

const RECEITA = {
	"manteiga": 4,
	"erva_de_gato": 2,
	"acucar": 4,
}

const ICONES_FRIGIDEIRA = {
	"manteiga": "res://Assets/UI/Ingredientes/ManteigaCubo.png",
	"erva_de_gato": "res://Assets/UI/Comida/icone_ervadegato.png",
	"acucar": "res://Assets/UI/Ingredientes/GraoAcucar.png",
}

var ingredientes_colocados = {
	"manteiga": 0,
	"erva_de_gato": 0,
	"acucar": 0,
}

var cozinhando: bool = false
var pronto: bool = false
var pos_inicial_espatula: Vector2
var centro_panela: Vector2
var tween_fogo: Tween

func _ready():
	$BotaoX.connect("input_event", _on_botao_x_input)
	$Espatula.connect("input_event", _on_espatula_input)
	pos_inicial_espatula = $Espatula.position
	centro_panela = $Frigideira.position + Vector2(0, -40)
	$Frigideira/PointLight2D.energy = 0
	$PainelIngredientes/Manteiga.connect("input_event", _on_manteiga_input)
	$PainelIngredientes/ErvaDeGato.connect("input_event", _on_erva_input)
	$PainelIngredientes/Acucar.connect("input_event", _on_acucar_input)
	atualizar_receita()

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
		var offset = Vector2(
			randf_range(-80, 80),
			randf_range(-60, 60)
		)
		sprite.position = offset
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
	Global.tray.append("erva_de_gato")
	get_tree().change_scene_to_file("res://Scenes/Cozinha.tscn")

func _on_botao_x_input(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed:
		get_tree().change_scene_to_file("res://Scenes/Cozinha.tscn")
