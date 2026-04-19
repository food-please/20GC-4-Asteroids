class_name Projectile extends Area2D

@export_category("Physics")

@export var allow_friendly_fire: = false

@export var fire_speed: = 100.0
@export var fire_velocity: = Vector2.ZERO

## The amount of velocity transferred to a hit object.
@export var knockback_factor: = 0.1

@export_category("Audio")
@export var hit_hull_sounds: Array[AudioStream]
@export var hit_shield_sounds: Array[AudioStream]

@export_category("Effect")
@export var hull_damage: = 1.0
@export var shield_damage: = 1.0

var source: Node2D

@onready var _visibility: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D


func _ready() -> void:
	_visibility.screen_exited.connect(queue_free)
	
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += fire_velocity*delta


func _on_area_entered(area: Area2D) -> void:
	if area != source:
		print("Found ", area.name) 


func _on_body_entered(body: Node2D) -> void:
	if body != source:
		if body.has_method("take_hit"):
			#print("Hit!")
			var new_hit: = Hit.new()
			if not hit_hull_sounds.is_empty(): 
				new_hit.hull_sfx = hit_hull_sounds.pick_random()
			if not hit_shield_sounds.is_empty(): 
				new_hit.shield_sfx = hit_shield_sounds.pick_random()
			
			new_hit.hull_damage = hull_damage
			new_hit.shield_damage = shield_damage
			
			new_hit.global_position = global_position
			new_hit.transferred_velocity = -fire_velocity * knockback_factor
			new_hit.knockback_direction =\
				 (body.global_position - global_position).normalized()
			
			body.take_hit(new_hit)
			
			queue_free()
