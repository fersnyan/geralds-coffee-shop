extends Node

var money: int = 0
var daily_earnings: int = 0
var current_order: Array = []
var tray: Array = []
var pending_payment: int = 0
var day: int = 1
var time_left: float = 60.0
var daily_goal: int = 80
var customers_served: int = 0
var plant_thirst: float = 0.0
var plant_last_watered_day: int = 1
var plant_last_pruned_day: int = -2
var customers_since_clean: int = 0
var broom_selected: bool = false
var music_player: AudioStreamPlayer
var day_started: bool = false
var queue_state: Array = []
var front_customer_order: Array = []
var queue_data: Array = []
# formato: [{ "sprite_index": int, "order": Array, "patience": float, "waiting_for_delivery": bool }]

var stock: Dictionary = {
	"erva_de_gato": 0,
}

var upgrades: Dictionary = {
	"bandeja_extra": false,
	"clientes_pacientes": false,
	"receita_cookie": false,
	"receita_erva_de_gato": false,
}

const PRICES = {
	"espresso": 10,
	"cafe_italiano": 12,
	"cha_ervas": 8,
	"bolo_morango": 15,
	"cookie": 15,
	"erva_de_gato": 12,
}

const ICONS = {
	"espresso": "res://Assets/Comida/icone_espresso.png",
	"cafe_italiano": "res://Assets/Comida/icone_cafeitaliano.png",
	"cha_ervas": "res://Assets/Comida/icone_chaervas.png",
	"bolo_morango": "res://Assets/Comida/icone_bolomorango.png",
	"cookie": "res://Assets/Comida/icone_cookie.png",
	"erva_de_gato": "res://Assets/Comida/icone_ervadegato.png",
}

func _ready():
	music_player = AudioStreamPlayer.new()
	add_child(music_player)
	music_player.stream = load("res://Assets/Audio/MusicaBG.mp3")

func _process(_delta):
	var scene = get_tree().current_scene
	if scene == null:
		return
	var scene_name = scene.name
	if scene_name in ["Loja", "Cozinha", "MiniGameCozinhar"]:
		if not music_player.playing:
			music_player.play()
	else:
		if music_player.playing:
			music_player.stop()
func _connect_scene_signal():
	get_tree().connect("tree_changed", _on_scene_changed)

func _on_scene_changed():
	var scene = get_tree().current_scene
	if scene == null:
		return
	var scene_name = scene.name
	if scene_name in ["Loja", "Cozinha", "MiniGameCozinhar"]:
		if not music_player.playing:
			music_player.play()
	else:
		music_player.stop()

func get_day_duration() -> float:
	var duration = 120.0 + (day - 1) * 30.0
	return min(duration, 180.0)

func start_day():
	time_left = get_day_duration()

func get_tray_capacity() -> int:
	if upgrades["bandeja_extra"]:
		return 4
	return 3

func add_to_tray(item: String) -> bool:
	if tray.size() >= get_tray_capacity():
		return false
	tray.append(item)
	return true

func get_daily_goal() -> int:
	var goal = 60 + (day - 1) * 50
	return min(goal, 300)
