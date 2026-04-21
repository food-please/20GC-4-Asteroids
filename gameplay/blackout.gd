extends Control

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var screen: ColorRect = $ColorRect


func blackout() -> void:
	screen.modulate.a = 1.0


func clear() -> void:
	screen.modulate.a = 0.0


func cover(time: = 1.0) -> void:
	anim.speed_scale = 1.0 / time
	anim.play("blackout")
	await anim.animation_finished


func reveal(time: = 1.0) -> void:
	anim.speed_scale = 1.0 / time
	anim.play_backwards("blackout")
	await anim.animation_finished
