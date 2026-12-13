extends Control

@export var play_button: Button
@export var options_button: Button

func _ready() -> void:
	play_button.pressed.connect(_on_play_button_pressed)
	options_button.pressed.connect(_on_options_button_pressed)

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://levels.tscn")

func _on_options_button_pressed() -> void:
	pass
