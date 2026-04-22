extends Node2D

@export var menu_state: PackedScene


func _ready() -> void:
	var root: = Blackout.get_parent()
	root.move_child.call_deferred(Blackout, root.get_child_count()-1)
	
	randomize()
	
	#Events.new_level.connect(_on_level_finished)
	$World/Asteroids.level_finished.connect(_on_level_finished)
	
	Player.ship = $World/Ship
	Player.ship.exploded.connect(_on_player_died)
	
	await get_tree().process_frame
	Events.pause_input.emit(true)
	
	Events.new_level.emit()
	
	await Blackout.reveal(0.5)
	
	Player.ship.anim.play("hyperspace_in")
	Music.play_sfx(Player.ship.warp_in_sfx)
	await Player.ship.anim.animation_finished
	Events.pause_input.emit(false)


func _on_player_died() -> void:
	await get_tree().create_timer(3).timeout
	
	if Player.lives > 0:
		var new_pos: = Vector2(randf() * 1152.0, randf() * 648.0)
		while $World/Asteroids.are_any_in_range(new_pos, 75.0) == true:
			new_pos = Vector2(randf() * 1152.0, randf() * 648.0)
		
		Player.ship.show()
		Player.ship.process_mode = Node.PROCESS_MODE_INHERIT
		Player.ship.anim.play("hyperspace_in")
		Music.play_sfx(Player.ship.warp_in_sfx)
		await Player.ship.anim.animation_finished
		
		Events.pause_input.emit(false)
	
	else:
		$UI/AnimationPlayer.play("hide")
		await Blackout.cover()
		Music.fade(1.2)
		await get_tree().create_timer(1.5).timeout
		get_tree().change_scene_to_packed(menu_state)

func _on_level_finished() -> void:
	await get_tree().process_frame
	Events.pause_input.emit(true)
	
	await get_tree().create_timer(0.5).timeout
	
	Player.ship.anim.play("hyperspace_out")
	Music.play_sfx(Player.ship.warp_out_sfx)
	await Player.ship.anim.animation_finished
	
	await get_tree().create_timer(2).timeout
	
	var new_pos: = Vector2(randf() * 1152.0, randf() * 648.0)
	Player.ship.position = new_pos
	Player.safe_point = new_pos
	
	Events.new_level.emit()
	await get_tree().process_frame
	Player.ship.anim.play("hyperspace_in")
	Music.play_sfx(Player.ship.warp_in_sfx)
	await Player.ship.anim.animation_finished
	Events.pause_input.emit(false)
	#Events.pause_input.emit(false)
