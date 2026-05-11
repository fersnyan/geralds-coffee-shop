extends Control

func _ready():
	update_money_label()
	update_buttons()

func update_money_label():
	$MoneyLabel.text = "Seu dinheiro: R$ " + str(Global.money)

func update_buttons():
	# Clientes Pacientes
	if Global.upgrades["clientes_pacientes"]:
		$ItemsContainer/PacienciaBotao.text = "Clientes Pacientes — COMPRADO ✅"
		$ItemsContainer/PacienciaBotao.disabled = true
	else:
		$ItemsContainer/PacienciaBotao.text = "Clientes Pacientes — R$80"

	# Cookie
	if Global.upgrades["receita_cookie"]:
		$ItemsContainer/CookieBotao.text = "Cookie — COMPRADO ✅"
		$ItemsContainer/CookieBotao.disabled = true
	else:
		$ItemsContainer/CookieBotao.text = "Cookie — R$40"

	# Erva de Gato
	if Global.upgrades["receita_erva_de_gato"]:
		$ItemsContainer/ErvaDeGatoBotao.text = "Erva de Gato — COMPRADO ✅"
		$ItemsContainer/ErvaDeGatoBotao.disabled = true
	else:
		$ItemsContainer/ErvaDeGatoBotao.text = "Erva de Gato — R$50"

	$NextButton.text = "Começar Dia " + str(Global.day)

func _on_paciencia_botao_pressed():
	if Global.money >= 80 and not Global.upgrades["clientes_pacientes"]:
		Global.money -= 80
		Global.upgrades["clientes_pacientes"] = true
		update_money_label()
		update_buttons()

func _on_cookie_botao_pressed():
	if Global.money >= 40 and not Global.upgrades["receita_cookie"]:
		Global.money -= 40
		Global.upgrades["receita_cookie"] = true
		update_money_label()
		update_buttons()

func _on_erva_de_gato_botao_pressed():
	if Global.money >= 50 and not Global.upgrades["receita_erva_de_gato"]:
		Global.money -= 50
		Global.upgrades["receita_erva_de_gato"] = true
		update_money_label()
		update_buttons()

func _on_next_button_pressed():
	Global.daily_earnings = 0
	Global.tray = []
	Global.current_order = []
	get_tree().change_scene_to_file("res://Scenes/Loja.tscn")
