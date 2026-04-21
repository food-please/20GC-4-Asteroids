extends Node2D


func _ready() -> void:
	Events.projectile_fired.connect(
		func _on_projectile_fired(projectile: Projectile) -> void:
			var current_parent: = projectile.get_parent()
			if current_parent != null:
				current_parent.remove_child(projectile)
			
			add_child(projectile, true)
	)
	
	Events.effect_created.connect(
		func _on_object_created(object: Node2D) -> void:
			var current_parent: = object.get_parent()
			if current_parent != null:
				current_parent.remove_child(object)
			
			add_child(object, true)
	)
