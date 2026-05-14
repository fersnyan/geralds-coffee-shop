extends Node2D

const QUEUE_POSITIONS = [
	Vector2(520, 310),
	Vector2(410, 310),
	Vector2(300, 310),
	Vector2(190, 310),
	Vector2(80, 310),
]
const MAX_QUEUE = 5
var queue: Array = []
var used_sprites: Array = []
var customer_scene = preload("res://Scenes/Customer.tscn")

func _ready():
	if Global.queue_data.size() > 0:
		restore_queue()
	else:
		spawn_customer()

func save_queue():
	Global.queue_data = []
	for c in queue:
		Global.queue_data.append({
			"sprite_index": c.sprite_index,
			"order": c.order.duplicate(),
			"patience": c.patience,
			"waiting_for_delivery": c.waiting_for_delivery,
		})

func restore_queue():
	for i in Global.queue_data.size():
		var data = Global.queue_data[i]
		var c = customer_scene.instantiate()
		if i == 0:
			c.is_front = true
		add_child(c)  # _ready() roda aqui, agora já sabe que é front
		c.restore_from_data(data)
		used_sprites.append(data["sprite_index"])
		queue.append(c)
	update_positions(false)
	await get_tree().create_timer(10.0).timeout
	spawn_customer()

func get_used_sprite_index() -> int:
	var available = []
	for i in range(9):
		if i not in used_sprites:
			available.append(i)
	if available.is_empty():
		used_sprites = []
		for i in range(9):
			available.append(i)
	var chosen = available[randi() % available.size()]
	used_sprites.append(chosen)
	return chosen

func free_sprite(index: int):
	used_sprites.erase(index)

func spawn_customer():
	if queue.size() >= MAX_QUEUE:
		return
	var c = customer_scene.instantiate()
	add_child(c)
	if queue.is_empty():
		c.set_as_front()
	queue.append(c)
	update_positions(true)
	await get_tree().create_timer(5.0).timeout
	spawn_customer()

func update_positions(animated: bool = true):
	for i in queue.size():
		if animated:
			var tween = create_tween()
			tween.tween_property(queue[i], "position", QUEUE_POSITIONS[i], 0.25).set_trans(Tween.TRANS_SINE)
		else:
			queue[i].position = QUEUE_POSITIONS[i]

func customer_served():
	queue.remove_at(0)
	update_positions(true)
	if queue.size() > 0:
		queue[0].set_as_front()
	await get_tree().create_timer(2.0).timeout
	spawn_customer()

func get_front_customer():
	if queue.size() > 0:
		return queue[0]
	return null
