extends Control


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_type():
		get_viewport().set_input_as_handled()
		get_tree().change_scene_to_packed(load("res://main_menu/main_menu.tscn"))
