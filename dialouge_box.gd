extends Control

@onready var text_label = $TextLabel
var dialogue_queue = [] 
var is_typing = false   

func _ready():
	add_to_group("dialogue_box")
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# ВОЗВРАЩАЕМ ЯКОРЯ (из твоего старого кода)
	anchor_top = 0.8
	anchor_bottom = 1.0
	anchor_left = 0.05
	anchor_right = 0.95
	offset_left = 0
	offset_right = 0
	offset_top = 0
	offset_bottom = -20

func start_dialogue(lines: Array):
	if lines.is_empty(): return
	dialogue_queue = lines.duplicate()
	show() # Принудительно показываем окно
	show_next_line()

func show_next_line():
	if dialogue_queue.is_empty():
		hide()
		return

	var current_text = dialogue_queue.pop_front()
	text_label.text = current_text
	text_label.visible_characters = 0
	is_typing = true
	
	var tween = create_tween()
	# Используем TRANS_LINEAR для равномерного появления текста
	tween.tween_property(text_label, "visible_characters", current_text.length(), current_text.length() * 0.04)
	await tween.finished
	is_typing = false

func _input(event):
	if event.is_action_pressed("ui_accept") or (event is InputEventKey and event.pressed and event.keycode == KEY_ENTER):
		if is_visible_in_tree():
			get_viewport().set_input_as_handled() 
			if is_typing:
				text_label.visible_characters = text_label.text.length()
			else:
				show_next_line()
