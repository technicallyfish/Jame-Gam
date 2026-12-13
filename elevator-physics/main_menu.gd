extends Control

@export var play_button: Button
@export var tutorial_button: Button

func _ready() -> void:
	play_button.pressed.connect(_on_play_button_pressed)
	tutorial_button.pressed.connect(_on_tutorial_button_pressed)

func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://levels.tscn")

func _on_tutorial_button_pressed() -> void:
	get_tree().change_scene_to_file("res://tutorial.tscn")
