extends Control

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var score: Label = $CenterContainer/VBoxContainer/Score
@onready var wave: Label = $CenterContainer/VBoxContainer/Wave
#@export var menu_state: PackedScene

func _ready() -> void:
	var root: = Blackout.get_parent()
	root.move_child.call_deferred(Blackout, root.get_child_count()-1)
	
	score.text = "Score: %d" % Player.score
	wave.text = "Wave: %d" % Player.wave
	
	await Blackout.reveal()
	anim.play("game_over")


func end_state() -> void:
	await Blackout.cover()
	get_tree().change_scene_to_packed(load("res://main_menu/main_menu.tscn"))
