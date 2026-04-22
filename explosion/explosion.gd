extends Marker2D

signal explosion_frame

const SFX: = [
	preload("res://explosion/sfx_exp_medium1.wav"),
	preload("res://explosion/sfx_exp_medium5.wav"),
	preload("res://explosion/sfx_exp_medium6.wav"),
	preload("res://explosion/sfx_exp_medium7.wav"),
	preload("res://explosion/sfx_exp_medium8.wav"),
	preload("res://explosion/sfx_exp_medium9.wav"),
]

@export var particle_colours: Gradient

@onready var _anim: AnimationPlayer = $AnimationPlayer
@onready var _particles: CPUParticles2D = $CPUParticles2D


func _ready() -> void:
	_particles.color_initial_ramp = particle_colours


func explode() -> void:
	Music.play_sfx(SFX.pick_random())
	_anim.play("explode")
	await _anim.animation_finished
	queue_free()


func signal_explosion_frame() -> void:
	explosion_frame.emit()
