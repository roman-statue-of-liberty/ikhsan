extends Area2D

const NEXT_SCENE = "res://Bathroom.tscn"
@onready var timer = $Timer

func _ready():
	# Соединяем сигналы, если они не соединены в редакторе
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	timer.timeout.connect(_on_timer_timeout)

func _on_body_entered(body):
	if body.is_in_group("player"):
		if GameState.has_lenses:
			timer.start()
			body.apply_transition_camera_effect()
			
			# Вместо await используем одноразовый таймер для начала затемнения
			get_tree().create_timer(1.6).timeout.connect(func():
				if not timer.is_stopped():
					Transition.play_fade_in_only()
			)
		else:
			var dialogue = get_tree().current_scene.find_child("DialogueBox", true, false)
			if dialogue:
				dialogue.start_dialogue(["Я ни черта не вижу, куда я пойду?"])

func _on_body_exited(body):
	if body.is_in_group("player"):
		timer.stop()
		# Мы НЕ сбрасываем здесь зум твином, так как это ломает камеру при спавне.
		# Если нужно сбросить эффект тряски, делаем это мгновенно:
		var camera = get_viewport().get_camera_2d()
		if camera:
			camera.offset = Vector2.ZERO

func _on_timer_timeout():
	# Принудительно завершаем переход
	Transition.transition_to(NEXT_SCENE)
