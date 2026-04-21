extends Label


func _ready() -> void:
	Player.score_changed.connect(
		func _on_score_changed() -> void:
			text = "SCORE: %d" % Player.score
	)
