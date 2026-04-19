extends CharacterBody2D

@export var acceleration: = 1000.0

## Angular acceleration
@export var aacc: = 1000.0

## Linear acceleration
@export var lacc: = 1000.0
@export var max_speed: = 240.0

var current_speed: = 0.0


## Move & rotate
#func _process(delta: float) -> void:
	#var target_speed: = Input.get_axis("decelerate", "accelerate")
	#current_speed = move_toward(current_speed, target_speed*max_speed, delta * lacc)
	#print(current_speed)
	#velocity.y = current_speed
	
	#var target_velocity: = Vector2()
	#target_velocity.x = Input.get_axis("strafe_left", "strafe_right")
	##target_velocity.y = Input.get_axis("decelerate", "accelerate")
	#target_velocity.y = Input.get_axis("accelerate", "decelerate")
	#target_velocity = target_velocity.normalized() * max_speed
	#
	#velocity = velocity.move_toward(target_velocity, delta*acceleration)
	#rotation = velocity.angle() + PI/2


## Follow pressed directions
#func _process(delta: float) -> void:
	#var target_velocity: = Vector2()
	#target_velocity.x = Input.get_axis("strafe_left", "strafe_right")
	##target_velocity.y = Input.get_axis("decelerate", "accelerate")
	#target_velocity.y = Input.get_axis("accelerate", "decelerate")
	#target_velocity = target_velocity.normalized() * max_speed
	#
	#velocity = velocity.move_toward(target_velocity, delta*acceleration)
	#rotation = velocity.angle() + PI/2


## Move to cursor
func _process(delta: float) -> void:
	rotation = (get_global_mouse_position() - position).angle() + PI/2
	
	var target_velocity: = Vector2()
	target_velocity.x = Input.get_axis("strafe_left", "strafe_right")
	##target_velocity.y = Input.get_axis("decelerate", "accelerate")
	target_velocity.y = Input.get_axis("accelerate", "decelerate")
	target_velocity = target_velocity.normalized() * max_speed
	target_velocity = target_velocity.rotated(rotation)
	
	velocity = velocity.move_toward(target_velocity, delta*acceleration)
	print(position, " ", get_global_mouse_position())
	#rotation = position - get_global_mouse_position()


func _physics_process(_delta: float) -> void:
	move_and_slide()
