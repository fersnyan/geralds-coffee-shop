extends CanvasLayer

var day_started: bool = false

func _ready():
	if not Global.day_started:
		Global.start_day()
		Global.day_started = true
	update_money()
	update_tray()
	$Tooltip.hide()

func show_tooltip(text: String, pos: Vector2):
	$Tooltip/TooltipLabel.text = text
	$Tooltip.position = pos + Vector2(10, -30)
	$Tooltip.show()

func hide_tooltip():
	$Tooltip.hide()

func _process(delta):
	if Global.time_left > 0:
		Global.time_left -= delta
		update_timer()
	else:
		Global.time_left = 0
		end_day()

func update_money():
	$MoneyPanel/MoneyLabel.text = "R$ " + str(Global.money)
	$DailyPanel/DailyLabel.text = "Hoje: R$ " + str(Global.daily_earnings)

func update_timer():
	var minutes = int(Global.time_left / 60)
	var seconds = int(Global.time_left) % 60
	$TimePanel/TimerLabel.text = "%d:%02d" % [minutes, seconds]

func update_tray():
	var tray_slots = $TrayPanel/TraySlots
	while tray_slots.get_child_count() < Global.get_tray_capacity():
		var slot = TextureRect.new()
		slot.name = "Slot" + str(tray_slots.get_child_count())
		slot.custom_minimum_size = Vector2(63, 50)
		tray_slots.add_child(slot)
	var slots = tray_slots.get_children()
	for i in slots.size():
		slots[i].visible = i < Global.get_tray_capacity()
		if i < Global.tray.size():
			slots[i].texture = load(Global.ICONS[Global.tray[i]])
		else:
			slots[i].texture = null

func end_day():
	Global.day_started = false
	get_tree().change_scene_to_file("res://Scenes/ResumoDoDia.tscn")
