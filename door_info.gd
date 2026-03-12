extends Area2D

func _ready():
	# Подключаем сигнал кодом, чтобы не зависеть от инспектора
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("player"):
		var bh = get_tree().get_first_node_in_group("bathroom_scene")
		if bh and bh.has_method("trigger_exit_check"):
			bh.trigger_exit_check()
		else:
			print("ОШИБКА: Сцена ванной не найдена в группе 'bathroom_scene'")
