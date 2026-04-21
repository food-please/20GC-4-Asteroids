extends Node

signal lives_changed
signal wave_changed
signal score_changed

const DEATH_TIMEOUT: = 2

const SAFE_RADIUS: = 150.0

var safe_point: Vector2 = Vector2.INF

var lives: = 3:
	set(value):
		if value != lives:
			lives = value
			lives_changed.emit()

var score: = 0:
	set(value):
		if value != score:
			score = value
			score_changed.emit()

var wave: = 0:
	set(value):
		if value != wave:
			wave = value
			wave_changed.emit()

var ship: Ship:
	set(value):
		print("Player ship set.")
		ship = value
		if ship != null:
			safe_point = ship.position
			ship.exploded.connect(
				func _on_ship_exploded() -> void:
					if not _lose_life():
						print ("Game over!")
					
					else:
						pass
			)


func _ready() -> void:
	Events.new_level.connect(
		func _on_new_level() -> void:
			wave = wave + 1
	)


func _lose_life() -> bool:
	lives = lives - 1
	return lives > 0
