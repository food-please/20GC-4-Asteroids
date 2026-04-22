class_name Ship extends CharacterBody2D

signal exploded()

## The offset applied to the object as it wraps around the screen.
const SCREEN_WRAP_OFFSET: = 32

const MAX_COLLISIONS_PER_FRAME: = 4

@export var stats: Stats

## Determines how much the ship will resist knockback from damage and collisions.
## The higher the value, the greater the resistance.
@export_range(0.0, 1.0, 0.02) var knockback_resist: = 0.0

@export var linear_acceleration: = 1500.0
@export var max_linear_speed: = 560.0
@export var angular_acceleration: = 6*PI
@export var max_angular_speed: = PI

@export var warp_in_sfx: AudioStream
@export var warp_out_sfx: AudioStream

## Determines how the object is currently rotating each frame. Positive is clockwise.
## Note that the object's velocity and current facing aren't necessarily related. This is usually
## only relevant when forward (or backwards) thrust is applied.
var angular_velocity: float = 0.0

@onready var _visibility: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

@onready var anim: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	assert(stats != null, "Ship %s needs stats!" % name)
	
	stats.hull_depleted.connect(explode, CONNECT_DEFERRED)
	
	_visibility.screen_exited.connect(
		func _on_screen_exited() -> void:
			var bounds: = get_viewport_rect()
			
			if position.x < 0:
				position.x = bounds.end.x + SCREEN_WRAP_OFFSET
			elif position.x > bounds.end.x:
				position.x = -SCREEN_WRAP_OFFSET
			
			if position.y < 0:
				position.y = bounds.end.y + SCREEN_WRAP_OFFSET
			elif position.y > bounds.end.y:
				position.y = -SCREEN_WRAP_OFFSET
			
			#print("Out of bounds!")
			#print(bounds)
			#print(position)
			#print(global_position)
	)


func _physics_process(delta: float) -> void:
	var num_collisions = 0
	var knockback_velocity: = Vector2.ZERO
	
	var collision: = move_and_collide(velocity*delta)
	while collision != null and num_collisions < MAX_COLLISIONS_PER_FRAME:
		var collider: = collision.get_collider()
		
		# If this Ship has hit another Ship, process the collision there as well.
		# This is necessary since only one CharacterBody2D will process this collision.
		if collider is Ship:
			collider.velocity = collider.knockback(-collision.get_normal(), velocity, self)
		elif collider is Asteroid:
			var asteroid_hit: = Hit.new()
			asteroid_hit.hull_damage = 1
			asteroid_hit.global_position = collider.position
			asteroid_hit.knockback_direction = collision.get_normal()
			
			take_hit(asteroid_hit)
		knockback_velocity += knockback(collision.get_normal(), collision.get_collider_velocity(),
			collider)
		
		collision = move_and_collide(collision.get_normal()*collision.get_remainder().length())
		num_collisions += 1
	
	if num_collisions > 0:
		velocity = knockback_velocity.limit_length(max_linear_speed)


## collider_velocity is fully transferred to the Ship.
func knockback(knockback_direction: Vector2, collider_velocity: Vector2, collider: Object = null,
		knockback_damping: = 1.0) -> Vector2:
	var knockback_velocity: = Vector2.ZERO
	var collision_speed: = velocity.length() + collider_velocity.length()
	
	knockback_velocity += knockback_direction * collision_speed * (1.0-knockback_resist) \
		* knockback_damping
	
	if collider != null and "collision_repulsion" in collider:
		knockback_velocity *= collider.collision_repulsion
	
	return knockback_velocity


func take_hit(hit: Hit) -> void:
	stats.hull -= hit.hull_damage
	
	if stats.hull > 0:
		#hit_sound.stop()
		#hit_sound.stream = hit.hull_sfx
		#hit_sound.play()
		
		velocity = knockback(hit.knockback_direction, hit.transferred_velocity)\
				.limit_length(max_linear_speed)
		
		anim.play("hurt")
		
		var new_explosion = load("res://explosion/dust_hit.tscn").instantiate()
		new_explosion.global_position = hit.global_position
		get_parent().add_child(new_explosion)
		new_explosion.explode(-hit.knockback_direction)


## Animate the destruction of the ship, playing a series of explosions before freeing the object.
func explode() -> void:
	# First of all, should disable further input
	# Weapons should no longer fire
	
	var explosion_scene: = preload("res://explosion/explosion.tscn")
	var explosion: = explosion_scene.instantiate()
	
	Music.play_sfx(preload("res://ship/sfx_exp_long4.wav"))
	
	exploded.emit()
	process_mode = Node.PROCESS_MODE_DISABLED
	
	get_parent().add_child(explosion)
	explosion.global_position = global_position
	explosion.explosion_frame.connect(_on_explosion_frame)
	#explosion.explosion_frame.connect(queue_free)
	explosion.explode()


func _on_explosion_frame() -> void:
	hide()
	velocity = Vector2.ZERO
