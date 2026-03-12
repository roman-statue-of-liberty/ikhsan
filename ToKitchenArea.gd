extends Area2D

const TARGET_SCENE = "res://Kitchen.tscn"
# Исправляем имя узла с $ExitTimer на $Timer
@onready var timer = $Timer 

func _ready():
	# Теперь переменная timer не будет пустой (null), и эта строка сработает
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	timer.timeout.connect(_on_timer_timeout)

func _on_body_entered(body):
	if body.is_in_group("player"):
		# 1. Сначала проверяем линзы
		if not GameState.has_lenses:
			var dialogue = get_tree().current_scene.find_child("DialogueBox", true, false)
			if dialogue:
				dialogue.start_dialogue(["Я ни черта не вижу, куда я пойду?"])
			return

		# 2. ПРОВЕРКА: Умылся ли он?
		if not GameState.washed_face:
			var dialogue = get_tree().current_scene.find_child("DialogueBox", true, false)
			if dialogue:
				dialogue.start_dialogue([
					"Сначала нужно привести себя в порядок.", 
					"Пойду умоюсь."
				])
			return

		# Если всё пройдено — запускаем переход
		timer.start()
		body.apply_transition_camera_effect()
		
		get_tree().create_timer(1.4).timeout.connect(func():
			if not timer.is_stopped():
				Transition.play_fade_in_only()
		)

func _on_body_exited(body):
	if body.is_in_group("player"):
		timer.stop()
		# Сбрасываем тряску камеры мгновенно
		var camera = get_viewport().get_camera_2d()
		if camera:
			camera.offset = Vector2.ZERO

func _on_timer_timeout():
	GameState.last_exit_name = "from_main" # Пометка для кухни, откуда мы пришли
	Transition.transition_to(TARGET_SCENE)
