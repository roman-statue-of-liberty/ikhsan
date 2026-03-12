extends Area2D

@export_file("*.tscn") var target_scene: String # Файл сцены, куда идем
@export var exit_name_marker: String = ""       # Пометка, откуда вышли (например "from_main")
@export var required_flag: String = ""          # Какой флаг нужен (например "washed_face")
@export var locked_message: Array[String] = ["Мне туда пока не нужно."]

@onready var timer = $Timer

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	# Безопасное подключение таймера
	if timer:
		timer.timeout.connect(_on_timer_timeout)

func _on_body_entered(body):
	if body.is_in_group("player"):
		# Проверяем, нужен ли флаг для прохода и есть ли он у нас
		if required_flag != "" and not GameState.get_flag(required_flag):
			var dialogue = get_tree().get_first_node_in_group("dialogue_box")
			if dialogue:
				dialogue.start_dialogue(locked_message)
			return
			
		# Если все ок, запускаем переход
		if timer:
			timer.start()
		if body.has_method("apply_transition_camera_effect"):
			body.apply_transition_camera_effect()
		
		get_tree().create_timer(1.4).timeout.connect(func():
			if timer and not timer.is_stopped():
				Transition.play_fade_in_only()
		)

func _on_body_exited(body):
	if body.is_in_group("player"):
		if timer:
			timer.stop()
		var camera = get_viewport().get_camera_2d()
		if camera:
			camera.offset = Vector2.ZERO

func _on_timer_timeout():
	GameState.last_exit_name = exit_name_marker
	Transition.transition_to(target_scene)
