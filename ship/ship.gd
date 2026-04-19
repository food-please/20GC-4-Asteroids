class_name Ship extends CharacterBody2D

## The offset applied to the object as it wraps around the screen.
const SCREEN_WRAP_OFFSET: = 32

const MAX_COLLISIONS_PER_FRAME: = 4

## Determines how much the ship will resist knockback from damage and collisions.
## The higher the value, the greater the resistance.
@export_range(0.0, 1.0, 0.02) var knockback_resist: = 0.0

@export var linear_acceleration: = 1500.0
@export var max_linear_speed: = 560.0
@export var angular_acceleration: = 6*PI
@export var max_angular_speed: = PI

## Determines how the object is currently rotating each frame. Positive is clockwise.
## Note that the object's velocity and current facing aren't necessarily related. This is usually
## only relevant when forward (or backwards) thrust is applied.
var angular_velocity: float = 0.0

@onready var _visibility: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

@onready var anim: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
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
