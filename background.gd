extends Node2D

@export var backgrounds: Array[PackedScene]

var current_index: = -1
var current_background: Node = null


func _ready() -> void:
	Events.new_level.connect(
		func _on_new_level() -> void:
			if backgrounds.is_empty():
				return
			
			if current_background:
				current_background.queue_free()
			
			current_index += 1
			if current_index >= backgrounds.size():
				current_index = 0
			current_background = backgrounds[current_index].instantiate()
			add_child(current_background)
	)
