extends Area2D

func _ready():
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if not body_exited.is_connected(_on_body_exited):
		body_exited.connect(_on_body_exited)

func _on_body_entered(body):
	if body.is_in_group("player"):
		body.set_meta("near_sink", true)

func _on_body_exited(body):
	if body.is_in_group("player"):
		body.set_meta("near_sink", false)

func _input(event):
	if event.is_action_pressed("interact"):
		var player = get_tree().get_first_node_in_group("player")
		
		# Проверяем, не открыт ли уже диалог
		var dialogue = get_tree().get_first_node_in_group("dialogue_box")
		if dialogue and dialogue.visible:
			return

		if player and player.get_meta("near_sink", false):
			var bathroom = get_tree().get_first_node_in_group("bathroom_scene")
			if not bathroom:
				bathroom = get_tree().current_scene
				
			if bathroom.has_method("interact_with_sink"):
				bathroom.interact_with_sink()
