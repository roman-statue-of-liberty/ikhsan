extends Node2D

@onready var player = $CharacterBody2D
@onready var spawn_points = $SpawnPoints

func _ready():
	GameState.update_ghost_audio_position(Vector2(-500, 200))
	if player:
		# Обновляем лимиты согласно твоему второму скриншоту
		player.call_deferred("setup_camera", 2, -55, 999, 434, 1.3)
		
		if GameState.last_exit_name == "from_main":
			var point = spawn_points.get_node("FromMain")
			if point:
				player.global_position = point.global_position
		
		GameState.last_exit_name = ""
