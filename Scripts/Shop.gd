extends Control

const BANDEJA_EXTRA_PRICE = 60
const CLIENTES_PACIENTES_PRICE = 80
const COOKIE_PRICE = 40
const ERVA_DE_GATO_PRICE = 50

func _ready():
	update_money_label()
	update_buttons()

func update_money_label():
	$MoneyLabel.text = "Seu dinheiro: R$ " + str(Global.money)

func update_buttons():
	if Global.upgrades["bandeja_extra"]:
		$ItemsContainer/BandejaBotao.text = "Bandeja +1 - COMPRADO"
		$ItemsContainer/BandejaBotao.disabled = true
	else:
		$ItemsContainer/BandejaBotao.text = "Bandeja +1 - R$" + str(BANDEJA_EXTRA_PRICE)
		$ItemsContainer/BandejaBotao.disabled = false

	if Global.upgrades["clientes_pacientes"]:
		$ItemsContainer/PacienciaBotao.text = "Clientes Pacientes - COMPRADO"
		$ItemsContainer/PacienciaBotao.disabled = true
	else:
		$ItemsContainer/PacienciaBotao.text = "Clientes Pacientes - R$" + str(CLIENTES_PACIENTES_PRICE)
		$ItemsContainer/PacienciaBotao.disabled = false

	if Global.upgrades["receita_cookie"]:
		$ItemsContainer/CookieBotao.text = "Cookie - COMPRADO"
		$ItemsContainer/CookieBotao.disabled = true
	else:
		$ItemsContainer/CookieBotao.text = "Cookie - R$" + str(COOKIE_PRICE)
		$ItemsContainer/CookieBotao.disabled = false

	if Global.upgrades["receita_erva_de_gato"]:
		$ItemsContainer/ErvaDeGatoBotao.text = "Erva de Gato - COMPRADO"
		$ItemsContainer/ErvaDeGatoBotao.disabled = true
	else:
		$ItemsContainer/ErvaDeGatoBotao.text = "Erva de Gato - R$" + str(ERVA_DE_GATO_PRICE)
		$ItemsContainer/ErvaDeGatoBotao.disabled = false

	$NextButton.text = "Comecar Dia " + str(Global.day)

func _on_bandeja_botao_pressed():
	if Global.money >= BANDEJA_EXTRA_PRICE and not Global.upgrades["bandeja_extra"]:
		Global.money -= BANDEJA_EXTRA_PRICE
		Global.upgrades["bandeja_extra"] = true
		update_money_label()
		update_buttons()

func _on_paciencia_botao_pressed():
	if Global.money >= CLIENTES_PACIENTES_PRICE and not Global.upgrades["clientes_pacientes"]:
		Global.money -= CLIENTES_PACIENTES_PRICE
		Global.upgrades["clientes_pacientes"] = true
		update_money_label()
		update_buttons()

func _on_cookie_botao_pressed():
	if Global.money >= COOKIE_PRICE and not Global.upgrades["receita_cookie"]:
		Global.money -= COOKIE_PRICE
		Global.upgrades["receita_cookie"] = true
		update_money_label()
		update_buttons()

func _on_erva_de_gato_botao_pressed():
	if Global.money >= ERVA_DE_GATO_PRICE and not Global.upgrades["receita_erva_de_gato"]:
		Global.money -= ERVA_DE_GATO_PRICE
		Global.upgrades["receita_erva_de_gato"] = true
		update_money_label()
		update_buttons()

func _on_next_button_pressed():
	Global.daily_earnings = 0
	Global.tray = []
	Global.current_order = []
	Global.queue_data = []
	Global.day_started = false
	get_tree().change_scene_to_file("res://Scenes/Loja.tscn")
