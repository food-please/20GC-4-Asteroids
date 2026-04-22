extends Marker2D

const SFX: = [
	preload("res://weapons/sfx_exp_short_hard2.wav"),
	preload("res://weapons/sfx_exp_short_hard3.wav"),
	preload("res://weapons/sfx_exp_short_hard4.wav"),
	preload("res://weapons/sfx_exp_short_hard5.wav"),
	preload("res://weapons/sfx_exp_short_hard6.wav"),
]

@onready var _anim: AnimationPlayer = $AnimationPlayer
@onready var _particles: CPUParticles2D = $CPUParticles2D


func explode(direction: Vector2) -> void:
	if not is_inside_tree():
		await ready
	
	_particles.direction = direction
	
	Music.play_sfx(SFX.pick_random())
	
	_anim.play("explode")
	await _anim.animation_finished
	queue_free()
