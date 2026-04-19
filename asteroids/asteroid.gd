@tool
class_name Asteroid extends AnimatableBody2D

signal exploded

enum Size { LARGE, SMALL, TINY }

const Properties: Dictionary[Size, Stats] = {
	Size.LARGE: preload("res://asteroids/asteroid_large.stats.tres"),
	Size.SMALL: preload("res://asteroids/asteroid_small.stats.tres"),
	Size.TINY: preload("res://asteroids/asteroid_tiny.stats.tres"),
}

const Textures: Dictionary[Size, Array] = {
	Size.LARGE: [preload("asteroid_large1.atlastex"),
		preload("asteroid_large2.atlastex"),
		preload("asteroid_large3.atlastex"),
		preload("asteroid_large4.atlastex")],
	
	Size.SMALL: [preload("asteroid_small1.atlastex"),
		preload("asteroid_small2.atlastex"),
		preload("asteroid_small3.atlastex"),
		preload("asteroid_small4.atlastex")],
	
	Size.TINY: [preload("res://asteroids/asteroid_tiny.atlastex")],
}

const CollisionShapes: Dictionary[Size, Shape2D] = {
	Size.LARGE: preload("res://asteroids/asteroid_large_collision.tres"),
	Size.SMALL: preload("res://asteroids/asteroid_small_collision.tres"),
	Size.TINY: preload("res://asteroids/asteroid_tiny_collision.tres")
}

@export var size: Size = Size.LARGE:
	set(value):
		if value == size:
			return
		
		size = value
		
		if not is_inside_tree():
			await ready
		
		collision_shape.shape = CollisionShapes.get(size)
		var possible_textures: Array = Textures.get(size)
		sprite.texture = possible_textures.pick_random()
		
		print("Set properties")
		stats = Properties.get(size)


var stats: Stats:
	set(value):
		if Engine.is_editor_hint():
			return
		
		if value != null:
			value = value.duplicate()
		
		stats = value
		if stats != null:
			if not stats.hull_depleted.is_connected(explode):
				stats.hull_depleted.connect(explode)

@export var impact_scene: PackedScene

var angular_speed: = 0.1
var velocity: = Vector2.ZERO

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	if Engine.is_editor_hint():
		set_process(false)
		set_physics_process(false)
	else:
		stats = Properties.get(size)
		
		velocity = Vector2(75, 0).rotated(randf_range(-PI, PI))


func _physics_process(delta: float) -> void:
	position += velocity*delta
	print(position, " ", velocity*delta)
	rotate(angular_speed*delta)


func take_hit(hit: Hit) -> void:
	stats.hull -= hit.hull_damage
	##print("Ouch! ", hit.hull_damage, " Remaining: ", stats.hull)
	#
	if stats.hull > 0:
		#SFX.play(hit.hull_sfx)
		
		#velocity = knockback(hit.knockback_direction, hit.transferred_velocity)
		#velocity = \
			#knockback(hit.knockback_direction, hit.transferred_velocity).limit_length(max_linear_speed)
		
		#anim.play("hurt")
		
		var impact_object = impact_scene.instantiate()
		impact_object.global_position = hit.global_position
		get_parent().add_child(impact_object)
		impact_object.explode(-hit.knockback_direction)


## Animate the destruction of the ship, playing a series of explosions before freeing the object.
func explode() -> void:
	var explosion_scene: = preload("res://explosion/explosion.tscn")
	var explosion: = explosion_scene.instantiate()
	
	get_parent().add_child(explosion)
	explosion.global_position = global_position
	explosion.explosion_frame.connect(_on_explosion_frame)
	explosion.explode()


func _on_explosion_frame() -> void:
	exploded.emit()
	
	queue_free()
	
	#Player.add_score(stats.score)
	
	#var max_new_children: int = PROPERTIES[size][MAX_NEW_ASTEROIDS]
	#var new_asteroids: = 0 if max_new_children <= 0 else (randi()%max_new_children + 1)
	#if new_asteroids > 0:
		#var new_size: = Size.SMALL
		#match size:
			#Size.HUGE:	new_size = Size.BIG
			#Size.BIG:	new_size = Size.MEDIUM
		#
		#print("New size: ", new_size, " New asteroids: ", new_asteroids)
		#split.emit(new_asteroids, new_size)
