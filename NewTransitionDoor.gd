extends Area2D

@export_file("*.tscn") var target_scene: String
@export var exit_marker: String = ""
@export var check_lenses: bool = true
@export var check_washed: bool = false
@export var check_anomaly: bool = false

var timer: Timer
var player_inside: CharacterBody2D = null # Запоминаем игрока

func _ready():
	timer = find_child("*Timer*", true, false)
	if not timer: return
		
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	timer.timeout.connect(_on_timeout)

func _process(_delta):
	# Если игрок стоит в зоне, таймер еще не запущен, а условия выполнены — запускаем!
	if player_inside and timer.is_stopped():
		if _can_transition():
			start_transition_sequence(player_inside)

func _can_transition() -> bool:
	if check_lenses and not GameState.has_lenses: return false
	if check_washed and not GameState.washed_face: return false
	if check_anomaly and not GameState.anomaly_resolved: return false
	return true

func start_transition_sequence(body):
	timer.start()
	if body.has_method("apply_transition_camera_effect"):
		body.apply_transition_camera_effect()
	
	get_tree().create_timer(timer.wait_time - 0.2).timeout.connect(func():
		if not timer.is_stopped(): 
			Transition.play_fade_in_only()
	)

func _on_body_entered(body):
	if body.is_in_group("player"):
		player_inside = body # Запомнили, что Ихсан тут
		
		# Если линзы или лицо не готовы — показываем диалог сразу
		var dialogue = get_tree().get_first_node_in_group("dialogue_box")
		if check_lenses and not GameState.has_lenses:
			if dialogue: dialogue.start_dialogue(["Я ни черта не вижу, куда я пойду?"])
			return
		if check_washed and not GameState.washed_face:
			if dialogue: dialogue.start_dialogue(["Сначала нужно умыться."])
			return
		
		# Если всё готово (включая аномалию), начинаем переход
		if _can_transition():
			start_transition_sequence(body)

func _on_body_exited(body):
	if body.is_in_group("player"):
		player_inside = null
		if timer: timer.stop()

func _on_timeout():
	GameState.last_exit_name = exit_marker
	Transition.transition_to(target_scene)
