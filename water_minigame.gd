extends Node2D
signal minigame_finished

const COLD_RANGE = Vector2(20, 40)
const HOT_RANGE = Vector2(35, 50)
const MAX_PRESSURE_THRESHOLD = 55.0

var active_tap = null 
var cold_percent = 0.0
var hot_percent = 0.0
var is_finishing = false
var volume_boost_factor: float = 2.7
var last_mouse_angle = 0.0

@onready var cold_tap = $ColdTap
@onready var hot_tap = $HotTap
@onready var water_sound = $WaterSound

func _ready():
	add_to_group("minigame")
	hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	if water_sound:
		water_sound.volume_db = -80
		water_sound.play()

func start_game():
	show()
	get_tree().paused = true
	is_finishing = false
	cold_tap.rotation_degrees = 0
	hot_tap.rotation_degrees = 0
	cold_percent = 0
	hot_percent = 0
	if water_sound: water_sound.volume_db = -80

func _process(_delta):
	if is_finishing: return
	if active_tap: update_tap_rotation()
	update_water_sound()

func update_water_sound():
	if not water_sound: return
	var total_percent = cold_percent + hot_percent
	if total_percent <= 0:
		water_sound.volume_db = -80
	else:
		var base_volume = lerp(-40.0, 0.0, total_percent / 200.0)
		var boost_db = (volume_boost_factor - 1.0) * 20.0 
		water_sound.volume_db = base_volume + boost_db

func _input(event):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			check_for_tap_click(get_local_mouse_position())
		elif active_tap:
			active_tap = null
			check_result()

func check_for_tap_click(mouse_pos):
	if mouse_pos.distance_to(cold_tap.position) < 100: active_tap = cold_tap
	elif mouse_pos.distance_to(hot_tap.position) < 100: active_tap = hot_tap
	if active_tap:
		last_mouse_angle = (get_local_mouse_position() - active_tap.position).angle()

func update_tap_rotation():
	var current_mouse_angle = (get_local_mouse_position() - active_tap.position).angle()
	var angle_delta = rad_to_deg(current_mouse_angle - last_mouse_angle)
	
	if angle_delta > 180: angle_delta -= 360
	elif angle_delta < -180: angle_delta += 360
	
	active_tap.rotation_degrees = clamp(active_tap.rotation_degrees + angle_delta, 0, 180)
	last_mouse_angle = current_mouse_angle
	
	var percent = (active_tap.rotation_degrees / 180.0) * 100
	if active_tap == cold_tap: cold_percent = percent
	else: hot_percent = percent

func check_result():
	var dialogue = get_tree().get_first_node_in_group("dialogue_box")
	if not dialogue: return
	
	var c_ok = cold_percent >= COLD_RANGE.x and cold_percent <= COLD_RANGE.y
	var h_ok = hot_percent >= HOT_RANGE.x and hot_percent <= HOT_RANGE.y

	if cold_percent > MAX_PRESSURE_THRESHOLD and hot_percent > MAX_PRESSURE_THRESHOLD:
		dialogue.start_dialogue(["Ой! Слишком сильный напор!"])
		return

	if c_ok and h_ok:
		dialogue.start_dialogue(["Вроде пошла тёпленькая..."])
		start_victory_sequence()
	else:
		var msg = "Нужно еще подстроить температуру."
		if cold_percent < 5 and hot_percent < 5: msg = "Напор слабый, надо открыть краны."
		elif h_ok and cold_percent < COLD_RANGE.x: msg = "Слишком горячо! Добавлю холодной."
		elif c_ok and hot_percent < HOT_RANGE.x: msg = "Холодновато... Нужно больше горячей."
		dialogue.start_dialogue([msg])

func start_victory_sequence():
	await get_tree().create_timer(2.5, true).timeout
	is_finishing = true
	var dialogue = get_tree().get_first_node_in_group("dialogue_box")
	if dialogue: dialogue.start_dialogue(["Вот, теперь хорошо."])
	
	var tw = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tw.tween_property(hot_tap, "rotation_degrees", 0, 1.0)
	tw.parallel().tween_property(cold_tap, "rotation_degrees", 0, 1.0)
	tw.parallel().tween_property(water_sound, "volume_db", -80, 1.5)
	
	await tw.finished
	finish_game()

func finish_game():
	if water_sound.stream: GameState.start_ghost_water(water_sound.stream)
	GameState.washed_face = true
	get_tree().paused = false
	minigame_finished.emit()
	hide()
