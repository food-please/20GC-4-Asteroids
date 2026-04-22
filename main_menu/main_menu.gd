extends Control

@export var menu_theme: AudioStream

@export var menu_live: AudioStream
@export var menu_pressed: AudioStream

@export var gameplay_state: PackedScene
@export var credits_state: PackedScene

@onready var anim: AnimationPlayer = $Label/AnimationPlayer
@onready var asteroids: AsteroidManager = $Asteroids
@onready var audio: AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	var root: = Blackout.get_parent()
	root.move_child.call_deferred(Blackout, root.get_child_count()-1)
	
	asteroids.populate_asteroid_field(asteroids.start_asteroids, Vector2.INF, 0)
	
	Music.play(menu_theme)
	
	set_process_unhandled_input(false)
	Blackout.blackout()
	await Blackout.reveal()
	set_process_unhandled_input(true)
	anim.play("blink")
	audio.stream = menu_live
	audio.play()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action("credits"):
		if event.is_released():
			get_tree().change_scene_to_packed(load("res://ui/credits/credits.tscn"))
	
	elif event.is_action_type():
		switch_to_game()


func switch_to_game() -> void:
	Player.score = 0
	Player.wave = 0
	Player.lives = 3
	
	audio.stream = menu_pressed
	audio.play()
	
	anim.play("pressed")
	set_process_unhandled_input(false)
	await anim.animation_finished
	
	await Blackout.cover()
	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_packed(gameplay_state)
