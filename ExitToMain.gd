extends Area2D

const MAIN_SCENE = "res://main.tscn"
# Исправлено: имя узла должно совпадать с тем, что в дереве сцены
@onready var timer = $ExitTimer 

func _ready():
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	timer.timeout.connect(_on_timer_timeout)

func _on_body_entered(body):
	# Переход срабатывает только если аномалия решена (стена исчезла)
	if body.is_in_group("player") and GameState.anomaly_resolved:
		timer.start()
		if body.has_method("apply_transition_camera_effect"):
			body.apply_transition_camera_effect()
		
		get_tree().create_timer(1.4).timeout.connect(func():
			if not timer.is_stopped():
				Transition.play_fade_in_only()
		)

func _on_body_exited(body):
	if body.is_in_group("player"):
		timer.stop()

func _on_timer_timeout():
	# Исправлено: метка выхода именно из ванной
	GameState.last_exit_name = "from_bathroom" 
	Transition.transition_to(MAIN_SCENE)
