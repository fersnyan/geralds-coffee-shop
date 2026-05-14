extends Control

func _ready():
	$TitleLabel.text = "Fim do Dia " + str(Global.day)
	$MoneyLabel.text = "Lucro do dia: R$ " + str(Global.daily_earnings)
	$GoalLabel.text = "Meta: R$ " + str(Global.get_daily_goal())
	$CustomersLabel.text = "Clientes atendidos: " + str(Global.customers_served)
	
	if Global.daily_earnings >= Global.get_daily_goal():
		$ResultLabel.text = "Você passou! 🎉"
		$NextButton.text = "Próximo Dia"
	else:
		$ResultLabel.text = "Tente novamente..."
		$NextButton.text = "Tentar Novamente"

func _on_next_button_pressed():
	if Global.daily_earnings >= Global.get_daily_goal():
		Global.day += 1
		Global.customers_served = 0
		Global.daily_earnings = 0
		Global.tray = []
		Global.current_order = []
		Global.queue_data = []
		Global.day_started = false
		get_tree().change_scene_to_file("res://Scenes/Shop.tscn")
	else:
		Global.customers_served = 0
		Global.daily_earnings = 0
		Global.money = 0
		Global.tray = []
		Global.current_order = []
		Global.queue_data = []
		Global.day_started = false
		get_tree().change_scene_to_file("res://Scenes/Loja.tscn")
