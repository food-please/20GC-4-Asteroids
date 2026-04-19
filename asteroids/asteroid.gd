@tool
class_name Asteroid extends AnimatableBody2D

enum Size { LARGE, SMALL, TINY }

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

@export var impact_scene: PackedScene

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var sprite: Sprite2D = $Sprite2D


func take_hit(hit: Hit) -> void:
	#stats.hull -= hit.hull_damage
	##print("Ouch! ", hit.hull_damage, " Remaining: ", stats.hull)
	#
	#if stats.hull > 0:
		#SFX.play(hit.hull_sfx)
		
		#velocity = knockback(hit.knockback_direction, hit.transferred_velocity)
		#velocity = \
			#knockback(hit.knockback_direction, hit.transferred_velocity).limit_length(max_linear_speed)
		
		#anim.play("hurt")
		
	var impact_object = impact_scene.instantiate()
	impact_object.global_position = hit.global_position
	get_parent().add_child(impact_object)
	impact_object.explode(-hit.knockback_direction)
