extends Node

# Флаги состояния
var intro_finished: bool = false
var has_lenses: bool = false
var bathroom_visited: bool = false
var washed_face: bool = false 
var anomaly_triggered: bool = false 
var anomaly_resolved: bool = false 
var last_exit_name: String = ""

# Настройки звука
var ghost_water_stream: AudioStreamPlayer2D = null
@export var global_water_volume_boost: float = 1.7

func _ready():
	ghost_water_stream = AudioStreamPlayer2D.new()
	add_child(ghost_water_stream)
	ghost_water_stream.max_distance = 1700
	ghost_water_stream.attenuation = 2.4
	ghost_water_stream.panning_strength = 2.0

func start_ghost_water(stream_file: AudioStream):
	if ghost_water_stream.playing: return 
	ghost_water_stream.stream = stream_file
	ghost_water_stream.volume_db = -80
	ghost_water_stream.play()
	
	var target_db = (global_water_volume_boost - 1.0) * 20.0
	create_tween().tween_property(ghost_water_stream, "volume_db", target_db, 2.0).set_trans(Tween.TRANS_SINE)

func update_ghost_audio_position(pos: Vector2):
	if ghost_water_stream:
		ghost_water_stream.global_position = pos

func stop_ghost_water():
	if ghost_water_stream.playing:
		var tw = create_tween()
		tw.tween_property(ghost_water_stream, "volume_db", -80, 1.0)
		await tw.finished
		ghost_water_stream.stop()
