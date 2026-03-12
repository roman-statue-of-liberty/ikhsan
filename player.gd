extends CharacterBody2D

@export var speed: float = 300.0
@export var acceleration: float = 1800.0
@export var friction: float = 1400.0
@export var jump_velocity: float = -650.0 
@export var gravity_scale: float = 2.0

var has_lenses: bool = false 
@onready var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")


func _ready():
	add_to_group("player")
	has_lenses = GameState.has_lenses
	# Принудительно обновляем визуал при старте, чтобы не было "мыла", если линзы уже есть
	_update_visual_effects()
	
	if not GameState.intro_finished:
		call_deferred("start_intro")
		
func _update_visual_effects():
	var shader_rect = get_tree().get_first_node_in_group("post_process")
	if shader_rect and shader_rect.material:
		var mat = shader_rect.material
		# Если GameState говорит, что линзы есть — убираем блюр сразу
		var blur = 0.0 if GameState.has_lenses else 2.5
		var vignette = 0.4 if GameState.has_lenses else 1.0
		mat.set_shader_parameter("blur_amount", blur)
		mat.set_shader_parameter("vignette_intensity", vignette)
		
		
func apply_transition_camera_effect():
	# Ищем узел ColorRect точно так же, как в других функциях
	var shader_rect = get_tree().get_first_node_in_group("post_process")
	
	if shader_rect and shader_rect.material:
		var mat = shader_rect.material
		var tw = create_tween().set_parallel(true)
		
		# Усиливаем виньетку и блюр для эффекта "забытья" при переходе
		tw.tween_property(mat, "shader_parameter/vignette_intensity", 2.0, 1.5)
		tw.tween_property(mat, "shader_parameter/blur_amount", 1.5, 1.5)
		
		# Добавляем легкую тряску камеры
		var camera = get_viewport().get_camera_2d()
		if camera:
			var shake_tw = create_tween()
			# Делаем 10 быстрых случайных смещений
			for i in range(10):
				shake_tw.tween_property(camera, "offset", Vector2(randf_range(-2, 2), randf_range(-2, 2)), 0.1)
			# Возвращаем камеру в покой
			shake_tw.tween_property(camera, "offset", Vector2.ZERO, 0.1)

func setup_camera(left, top, right, bottom, zoom_value = 1.0):
	var camera = $Camera2D
	if camera:
		var old_tweens = get_tree().get_processed_tweens()
		for t in old_tweens: t.kill() 
		
		camera.limit_left = left
		camera.limit_top = top
		camera.limit_right = right
		camera.limit_bottom = bottom
		camera.zoom = Vector2(zoom_value, zoom_value)
		camera.offset = Vector2.ZERO
		camera.force_update_scroll()

func wear_lenses():
	# Если мы зашли сюда, значит кнопка нажата
	if GameState.has_lenses: 
		print("DEBUG: Линзы уже были в GameState, но я обновлю визуал на всякий случай")
		_update_visual_effects()
		return 
	
	print("DEBUG: Начинаю процесс надевания линз...")
	GameState.has_lenses = true
	has_lenses = true
	
	var shader_rect = get_tree().get_first_node_in_group("post_process")
	if shader_rect and shader_rect.material:
		var mat = shader_rect.material
		var tw = create_tween().set_parallel(true)
		
		# Плавно убираем эффекты
		tw.tween_property(mat, "shader_parameter/blur_amount", 0.0, 2.0)
		tw.tween_property(mat, "shader_parameter/chromatic_offset", 0.0, 2.0)
		tw.tween_property(mat, "shader_parameter/distortion_strength", 0.0, 2.0)
		tw.tween_property(mat, "shader_parameter/vignette_intensity", 0.4, 2.0)
		
		await tw.finished
		print("DEBUG: Анимация линз завершена")
		
		var dialogue = get_tree().get_first_node_in_group("dialogue_box")
		if dialogue:
			dialogue.start_dialogue(["Вот теперь всё чётко...", "Осталось только умыться."])
			
			
func start_intro():
	await get_tree().create_timer(2.0).timeout
	var dialogue = get_tree().get_first_node_in_group("dialogue_box")
	if dialogue:
		dialogue.start_dialogue(["Что-то все мутно...", "Надо линзы надеть."])
		GameState.intro_finished = true

func _physics_process(delta):
	# Блокировка управления, если открыт диалог
	var dialogue = get_tree().get_first_node_in_group("dialogue_box")
	if dialogue and dialogue.visible:
		velocity.x = 0
		if not is_on_floor():
			velocity.y += gravity * gravity_scale * delta
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += gravity * gravity_scale * delta

	# ПРЫЖОК (Проверь Action "jump" в Input Map!)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity

	var direction = Input.get_axis("move_left", "move_right")
	if direction != 0:
		velocity.x = move_toward(velocity.x, direction * speed, acceleration * delta)
		if has_node("Sprite2D"): $Sprite2D.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, friction * delta)

	move_and_slide()


func _input(event):
	# Дублируем проверку L для надежности
	if event is InputEventKey and event.pressed and event.keycode == KEY_L:
		wear_lenses()
