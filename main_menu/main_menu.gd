extends Control

@export var gameplay_state: PackedScene

@onready var anim: AnimationPlayer = $Label/AnimationPlayer
@onready var asteroids: AsteroidManager = $Asteroids

func _ready() -> void:
	var root: = Blackout.get_parent()
	root.move_child.call_deferred(Blackout, root.get_child_count()-1)
	
	asteroids.populate_asteroid_field(asteroids.start_asteroids, Vector2.INF, 0)
	
	print("STart blackout")
	set_process_unhandled_input(false)
	Blackout.blackout()
	await Blackout.reveal()
	set_process_unhandled_input(true)
	anim.play("blink")
	print("End")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_type():
		switch_to_game()


func switch_to_game() -> void:
	anim.play("pressed")
	set_process_unhandled_input(false)
	await anim.animation_finished
	
	# Add screen blackout...
	
	# Swap gamestates
	await Blackout.cover()
	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_packed(gameplay_state)
