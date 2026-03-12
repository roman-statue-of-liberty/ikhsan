extends Area2D

var player_in_range = false

func _ready():
	# Соединяем сигналы через обычные функции для надежности
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_in_range = true
		print("ТУМБОЧКА: Игрок подошел")

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_in_range = false
		print("ТУМБОЧКА: Игрок отошел")

func _input(event):
	# Если нажимаем E и мы рядом
	if player_in_range and event.is_action_pressed("interact"):
		print("ТУМБОЧКА: Нажата кнопка взаимодействия")
		
		if not GameState.has_lenses:
			var player = get_tree().get_first_node_in_group("player")
			if player:
				player.wear_lenses()
				# Вместо monitoring = false лучше просто отключить коллизию
				# чтобы зона больше не мешала
				set_deferred("monitoring", false)
		else:
			var dialogue = get_tree().get_first_node_in_group("dialogue_box")
			if dialogue: 
				dialogue.start_dialogue(["Я уже надел линзы."])
