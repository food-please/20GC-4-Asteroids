extends Label

func _ready() -> void:
	Player.lives_changed.connect(
		func _on_lives_changed() -> void:
			text = "LIVES: %d" % Player.lives
	)
	
