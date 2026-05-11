extends Area2D

func _input_event(_viewport, event, _shape):
	if event is InputEventMouseButton and event.pressed:
		if Global.pending_payment > 0:
			var customer = get_tree().get_root().get_node("Level01/QueueManager").get_front_customer()
			if customer:
				customer.show_heart()
		elif Global.tray.is_empty():
			print("Nenhum pedido pra cobrar!")
		else:
			print("Entregue o pedido primeiro!")
