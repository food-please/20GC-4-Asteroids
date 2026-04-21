extends Control

@onready var anim: AnimationPlayer = $AnimationPlayer
#@export var menu_state: PackedScene

func _ready() -> void:
	var root: = Blackout.get_parent()
	root.move_child.call_deferred(Blackout, root.get_child_count()-1)
	
	await Blackout.reveal()
	anim.play("game_over")


func end_state() -> void:
	print("That's that!")
	await Blackout.cover()
	get_tree().change_scene_to_packed(load("res://main_menu/main_menu.tscn"))
