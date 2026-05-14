extends Area2D

var order: Array = []
var sprite_index: int = 0
var patience: float = 100.0
var patience_rate: float = 3.0
var is_waiting: bool = true
@export var is_front: bool = false
@export var waiting_for_delivery: bool = false

const SPRITES = [
	"res://Assets/Customer/Cliente01.png",
	"res://Assets/Customer/Cliente02.png",
	"res://Assets/Customer/Cliente03.png",
	"res://Assets/Customer/Cliente04.png",
	"res://Assets/Customer/Cliente05.png",
	"res://Assets/Customer/Cliente06.png",
	"res://Assets/Customer/Cliente07.png",
	"res://Assets/Customer/ClienteBob.png",
	"res://Assets/Customer/ClienteHumano.png",
]

func get_menu() -> Array:
	var menu = []
	if Global.day == 1:
		menu = [
			["espresso"],
			["cafe_italiano"],
			["cha_ervas"],
			["bolo_morango"],
		]
	else:
		menu = [
			["espresso"],
			["cafe_italiano"],
			["cha_ervas"],
			["bolo_morango"],
			["espresso", "bolo_morango"],
			["cafe_italiano", "bolo_morango"],
			["cha_ervas", "bolo_morango"],
		]
	if Global.upgrades["receita_cookie"]:
		menu.append(["cookie"])
		if Global.day >= 2:
			menu.append(["cookie", "bolo_morango"])
	if Global.upgrades["receita_erva_de_gato"]:
		menu.append(["erva_de_gato"])
		if Global.day >= 2:
			menu.append(["erva_de_gato", "bolo_morango"])
	return menu

func _ready():
	$OrderBubble.hide()
	$QuestionMark.hide()
	$Heart.hide()
	$PatienceBar.show()
	if Global.upgrades["clientes_pacientes"]:
		patience_rate = 1.5
	else:
		patience_rate = 3.0
	# só gera dados novos se não foi restaurado
	if order.is_empty():
		var menu = get_menu()
		order = menu[randi() % menu.size()]
		sprite_index = get_parent().get_used_sprite_index()
		$Sprite2D.texture = load(SPRITES[sprite_index])
	if is_front:
		if waiting_for_delivery:
			show_order_icons(false)
		else:
			$QuestionMark.show()
		
func restore_from_data(data: Dictionary):
	sprite_index = data["sprite_index"]
	order = data["order"].duplicate()
	patience = data["patience"]
	waiting_for_delivery = data["waiting_for_delivery"]
	$Sprite2D.texture = load(SPRITES[sprite_index])
	if waiting_for_delivery and is_front:
		show_order_icons(false)
	elif is_front:
		$QuestionMark.show()
func set_as_front():
	is_front = true
	$QuestionMark.show()

func show_order_icons(play_sound: bool = true):
	$QuestionMark.hide()
	$OrderBubble.show()
	if play_sound:
		$AtenderCliente.play()
	for item in order:
		var icon = TextureRect.new()
		icon.texture = load(Global.ICONS[item])
		icon.custom_minimum_size = Vector2(24, 24)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		$OrderBubble.add_child(icon)

func _input_event(_viewport, event, _shape):
	if not is_front:
		return
	if waiting_for_delivery == false:
		if event is InputEventMouseButton and event.pressed:
			Global.current_order = order
			waiting_for_delivery = true
			show_order_icons()
			print("Pedido recebido: ", order)
	elif event is InputEventMouseButton and event.pressed:
		var tray_sorted = Global.tray.duplicate()
		var order_sorted = order.duplicate()
		tray_sorted.sort()
		order_sorted.sort()
		if tray_sorted == order_sorted:
			var total = 0
			for item in order:
				total += Global.PRICES[item]
			Global.money += total
			Global.daily_earnings += total
			Global.customers_served += 1
			Global.customers_since_clean += 1
			if Global.customers_since_clean >= 2:
				Global.customers_since_clean = 0
				spawn_stain()
			get_tree().get_root().get_node("Loja/CanvasLayer").update_money()
			Global.tray = []
			Global.current_order = []
			get_tree().get_root().get_node("Loja/CanvasLayer").update_tray()
			is_front = false
			is_waiting = false
			$OrderBubble.hide()
			$PatienceBar.hide()
			$Heart.show()
			$CashSound.play()
			get_tree().get_root().get_node("Loja/QueueManager").free_sprite(sprite_index)
			get_tree().get_root().get_node("Loja/QueueManager").customer_served()
			$CollisionShape2D.disabled = true
			z_index = 10
			var tween = create_tween()
			tween.parallel().tween_property(self, "position", position + Vector2(0, -28), 0.35).set_trans(Tween.TRANS_SINE)
			tween.parallel().tween_property(self, "modulate:a", 0.0, 0.35)
			await tween.finished
			queue_free()
		else:
			print("Bandeja errada! Tem: ", Global.tray, " Precisa: ", order)

func _process(delta):
	if not is_waiting:
		return
	patience -= patience_rate * delta
	$PatienceBar.value = patience
	if patience > 60:
		$PatienceBar.modulate = Color.GREEN
	elif patience > 30:
		$PatienceBar.modulate = Color.YELLOW
	else:
		$PatienceBar.modulate = Color.RED
	if patience <= 0:
		go_away()

func go_away():
	is_waiting = false
	Global.current_order = []
	Global.tray = []
	get_tree().get_root().get_node("Loja/CanvasLayer").update_tray()
	get_tree().get_root().get_node("Loja/QueueManager").free_sprite(sprite_index)
	get_tree().get_root().get_node("Loja/QueueManager").customer_served()
	queue_free()

func spawn_stain():
	var stain = preload("res://Scenes/Mancha.tscn").instantiate()
	var stain_positions = [
		Vector2(200, 520),
		Vector2(350, 520),
		Vector2(500, 520),
		Vector2(650, 520),
	]
	stain.position = stain_positions[randi() % stain_positions.size()]
	get_tree().get_root().get_node("Loja").add_child(stain)
