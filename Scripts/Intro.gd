extends Control

var dialogues = [
	"O cheiro de bolo já está no ar. O café da manhã é realmente feito para contemplar.....",
	"Bom dia! O primeiro cliente chegou!"
]

var current_index = 0
var current_char = 0
var is_typing = false
var full_text = ""
var type_speed = 0.05  # segundos entre cada letra

func _ready():
	$DialogueBox/Continue.hide()
	start_dialogue(0)

func start_dialogue(index: int):
	full_text = dialogues[index]
	current_char = 0
	is_typing = true
	$DialogueBox/DialogueLabel.text = ""
	$DialogueBox/Continue.hide()
	type_next_char()

func type_next_char():
	if current_char < full_text.length():
		$DialogueBox/DialogueLabel.text = full_text.substr(0, current_char + 1)
		current_char += 1
		$DialogueBox/TypeSound.play()  # som de digitando
		await get_tree().create_timer(type_speed).timeout
		type_next_char()
	else:
		is_typing = false
		$DialogueBox/Continue.show()  # mostra o triângulo

func _input(event):
	if event is InputEventMouseButton and event.pressed:
		if is_typing:
			# clicou durante digitação — mostra texto completo imediatamente
			$DialogueBox/DialogueLabel.text = full_text
			current_char = full_text.length()
			is_typing = false
			$DialogueBox/Continue.show()
		else:
			# clicou após texto completo — próxima fala
			current_index += 1
			if current_index < dialogues.size():
				start_dialogue(current_index)
			else:
				# acabou o diálogo — vai p Loja
				get_tree().change_scene_to_file("res://Scenes/Loja.tscn")
