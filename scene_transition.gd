extends CanvasLayer

@onready var animation_player = $AnimationPlayer
@onready var overlay = $Overlay

func _ready():
	overlay.visible = false
	overlay.modulate.a = 0

func play_fade_in_only():
	overlay.visible = true
	animation_player.play("fade_to_black")

func transition_to(target_scene_path: String):
	if overlay.modulate.a < 0.1:
		play_fade_in_only()
		await animation_player.animation_finished
	
	await get_tree().create_timer(0.2).timeout
	get_tree().change_scene_to_file(target_scene_path)
	
	animation_player.play("fade_to_normal")
	await animation_player.animation_finished
	overlay.visible = false
