extends Node

@onready var audio_player = $AudioStreamPlayer

func play_track(new_stream: AudioStream):
	if audio_player.stream == new_stream and audio_player.playing: return
	
	var tween = create_tween()
	tween.tween_property(audio_player, "volume_db", -80, 0.5)
	tween.tween_callback(func():
		audio_player.stream = new_stream
		audio_player.play()
		audio_player.volume_db = 0
	)

func stop_music():
	var tween = create_tween()
	tween.tween_property(audio_player, "volume_db", -80, 1.0)
	tween.tween_callback(audio_player.stop)
