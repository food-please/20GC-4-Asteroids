extends Node2D

const ASTEROID_SCENE: = preload("res://asteroids/asteroid.tscn")

signal level_finished

@export var start_asteroids: = 10
@export var new_asteroids_per_wave: = 5
@export var wave_speed_percentage_increase: = 0.15


func _ready() -> void:
	Events.new_level.connect(
		func _on_new_level() -> void:
			await get_tree().process_frame
			var num_asteroids = start_asteroids + Player.wave*new_asteroids_per_wave
			populate_asteroid_field(num_asteroids, Player.safe_point, Player.SAFE_RADIUS)
			Player.safe_point = Vector2.INF
			
			for asteroid: Asteroid in get_children():
				asteroid.velocity = asteroid.velocity * (1.0 \
					+ wave_speed_percentage_increase*Player.wave)
	)
	
	await get_parent().ready
	
	await get_tree().process_frame
	
	#populate_asteroid_field(start_asteroids, Player.safe_point, Player.SAFE_RADIUS)
	#Player.safe_point = Vector2.INF
	#print("Num asteroids: ", get_child_count())


func are_any_in_range(point: Vector2, distance: float) -> bool:
	for asteroid: Asteroid in get_children():
		if (point - asteroid.position).length() < distance:
			return true
	
	return false


func populate_asteroid_field(num_asteroids: int, safe_point: Vector2, safe_radius: float) -> void:
	for i in range(num_asteroids):
		add_random_asteroid(safe_point, safe_radius)


func add_random_asteroid(safe_point: = Vector2.INF, safe_radius: = 0.0) -> void:
	var new_asteroid: = ASTEROID_SCENE.instantiate()
	add_child(new_asteroid)
	new_asteroid.exploded.connect(_on_asteroid_exploded.bind(new_asteroid))
	#new_asteroid.split.connect(_on_asteroid_split.bind(new_asteroid))
	
	var asteroid_sizes: = Asteroid.Size.values()
	new_asteroid.size = asteroid_sizes.pick_random()
	
	new_asteroid.global_position = Vector2(randf() * 1152.0, randf() * 648.0)
	
	if !safe_point == Vector2.INF:
		while (new_asteroid.global_position - safe_point).length() < safe_radius:
			new_asteroid.global_position = Vector2(randf() * 1152.0, randf() * 648.0)


func check_level() -> void: 
	await get_tree().process_frame
	print("Remaining: ", get_child_count())
	if get_child_count() == 0:
		print("None!")
		level_finished.emit()
		


func _on_asteroid_exploded(asteroid: Asteroid) -> void:
	var type: AsteroidType = asteroid.Types.get(asteroid.size)
	Player.score += 1
	
	if type.max_new_asteroids > 0 and type.split_chance > 0.0:
		var num_new_asteroids: = randi_range(1, type.max_new_asteroids)
		var rand_angle: = randf_range(-PI, PI)
		for i in range(num_new_asteroids):
			var new_asteroid: = ASTEROID_SCENE.instantiate()
			add_child(new_asteroid)
			new_asteroid.exploded.connect(_on_asteroid_exploded.bind(new_asteroid))
			
			var new_size: Asteroid.Size
			match asteroid.size:
				Asteroid.Size.LARGE:
					new_size = Asteroid.Size.SMALL
				_:
					new_size = Asteroid.Size.TINY
			new_asteroid.size = new_size
			new_asteroid.global_position = asteroid.global_position
			
			new_asteroid.velocity = Vector2(100, 0).rotated(rand_angle + i*2*PI/num_new_asteroids \
				+ randf_range(-PI/4, PI/4))
			asteroid.velocity = asteroid.velocity * (1.0 \
					+ wave_speed_percentage_increase*Player.wave)
	
	else:
		check_level.call_deferred()
