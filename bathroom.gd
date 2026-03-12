extends Node2D

@onready var door_blocker = $DoorBlocker 
@onready var minigame = $WaterMinigame

func _ready():
	# Важно: добавляем в группу программно на случай, если забыли в инспекторе
	add_to_group("bathroom_scene") 
	
	if minigame:
		if not minigame.minigame_finished.is_connected(_on_minigame_finished):
			minigame.minigame_finished.connect(_on_minigame_finished)
	
	_update_door_state()

func interact_with_sink():
	var dialogue = get_tree().get_first_node_in_group("dialogue_box")
	
	if GameState.washed_face:
		if GameState.anomaly_triggered and not GameState.anomaly_resolved:
			if dialogue:
				dialogue.start_dialogue([
					"Да вроде сухо... Краны закрыты.",
					"Наверное, это с кухни звук. Пойду проверю."
				])
			GameState.anomaly_resolved = true
			
			# УДАЛЕНО: GameState.stop_ghost_water() 
			# Теперь звук будет играть дальше, пока ты не выключишь его где-то еще
			
			_update_door_state() 
		else:
			if dialogue: dialogue.start_dialogue(["Я уже умылся."])
	else:
		if dialogue: dialogue.start_dialogue(["Так, надо освежиться..."])
		await get_tree().create_timer(1.0).timeout
		if minigame: minigame.start_game()
		
		
func trigger_exit_check():
	var dialogue = get_tree().get_first_node_in_group("dialogue_box")
	print("DEBUG: Игрок в зоне двери. Washed: ", GameState.washed_face, " Anomaly: ", GameState.anomaly_triggered)
	
	if not GameState.washed_face:
		if dialogue: dialogue.start_dialogue(["Сначала нужно умыться."])
	
	elif not GameState.anomaly_triggered:
		# ТРИГГЕР АНОМАЛИИ
		if dialogue:
			dialogue.start_dialogue(["Что это за звук? Я же выключил краны..."])
		
		# 1. Устанавливаем точку источника звука (950, 200)
		GameState.update_ghost_audio_position(Vector2(950, 200))
		
		# 2. Включаем сам звук
		GameState.anomaly_triggered = true
		if minigame and minigame.has_node("WaterSound"):
			GameState.start_ghost_water(minigame.get_node("WaterSound").stream)
			
			
func _on_minigame_finished():
	GameState.washed_face = true
	print("DEBUG: Лицо умыто. Иди к двери.")
	_update_door_state()

func _update_door_state():
	if GameState.washed_face and GameState.anomaly_resolved:
		if is_instance_valid(door_blocker):
			door_blocker.queue_free()
			print("СИСТЕМА: Путь свободен")
