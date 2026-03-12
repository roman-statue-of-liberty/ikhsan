extends Node2D

# Уточняем путь к игроку согласно скриншоту (Main -> World -> Player)
@onready var player = $World/Player 
@onready var spawn_points = $SpawnPoints

func _ready():
	
	GameState.update_ghost_audio_position(Vector2(550, 250))
	print("СИСТЕМА: Загрузка Main. Откуда пришли: ", GameState.last_exit_name)

	if GameState.last_exit_name == "from_bathroom":
		var point = spawn_points.get_node("FromBathroom")
		if player and point:
			player.call_deferred("set_global_position", point.global_position)
			player.call_deferred("setup_camera", -90, 2, 1230, 556, 1.3) 
		GameState.last_exit_name = ""
		
	# --- НОВЫЙ БЛОК ДЛЯ КУХНИ ---
	elif GameState.last_exit_name == "from_kitchen":
		var point = spawn_points.get_node("FromKitchen")
		if player and point:
			player.call_deferred("set_global_position", point.global_position)
			player.call_deferred("setup_camera", -90, 2, 1230, 556, 1.3)
			print("СИСТЕМА: Игрок вернулся с кухни в точку FromKitchen")
		GameState.last_exit_name = ""
	# ----------------------------
		
	elif GameState.last_exit_name == "start" or GameState.last_exit_name == "":
		var default_point = spawn_points.get_node("DefualtSpawn")
		if player and default_point:
			player.call_deferred("set_global_position", default_point.global_position)
			player.call_deferred("setup_camera", -90, 2, 1230, 556, 1.3)
