extends Node2D

var volume_tween: Tween = null

@onready var music: AudioStreamPlayer = $AudioStreamPlayer


func play(new_track: AudioStream, fade_time: float = 0.3) -> void:
	if new_track == music.stream:
		return
	
	if music.stream != null:
		await fade(fade_time)
	
	music.volume_db = 0.0
	music.stream = new_track
	
	if music.stream != null:
		music.play()


func fade(fade_time: = 0.3) -> void:
	if volume_tween:
		volume_tween.kill()
	volume_tween = create_tween()
	volume_tween.tween_property(music, "volume_db", -80.0, fade_time)
	
	await volume_tween.finished
	music.stream = null


func play_sfx(effect: AudioStream) -> void:
	if effect != null:
		var new_player: = AudioStreamPlayer.new()
		new_player.stream = effect
		add_child(new_player)
		
		new_player.play()
		await new_player.finished
		
		new_player.queue_free()
