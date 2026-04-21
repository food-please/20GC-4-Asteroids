extends Label

func _ready() -> void:
	Player.wave_changed.connect(
		func _on_wave_changed() -> void:
			text = "WAVE: %d" % Player.wave
	)
