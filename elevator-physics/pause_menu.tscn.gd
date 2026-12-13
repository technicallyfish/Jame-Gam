extends Panel

@export var restart_button: Button
@export var main_menu_button: Button
@export var options_button: Button
@export var resume_button: Button

@export var passenger_spawner: Node2D

var previous_menu: Panel = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	restart_button.pressed.connect(_on_restart_button_pressed)
	main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	options_button.pressed.connect(_on_options_button_pressed)
	resume_button.pressed.connect(_on_resume_button_pressed)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if get_tree().paused:
			_on_resume_button_pressed()
		else: 
			var pause_state = not get_tree().paused
			get_tree().paused = pause_state
			visible = pause_state
		
			# *** FIX INSTRUCTIONS OVERLAPPING BUG
			if get_tree().current_scene.scene_file_path != "res://ending.tscn" and get_tree().current_scene.scene_file_path != "res://tutorial.tscn": 
					for menu in [passenger_spawner.next_level_ui, passenger_spawner.fail_level_ui, passenger_spawner.win_game_ui]:
						if menu.visible:
							previous_menu = menu
							menu.visible = false
							break

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	visible = false
	if get_tree().current_scene.scene_file_path == "res://ending.tscn" or get_tree().current_scene.scene_file_path == "res://tutorial.tscn": 
		get_tree().reload_current_scene()
	else:
		passenger_spawner.restart_current_level()
	

func _on_main_menu_button_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _on_options_button_pressed() -> void:
	pass 

func _on_resume_button_pressed() -> void:
	get_tree().paused = false
	visible = false
	
	if previous_menu != null:
		previous_menu.visible = true
		previous_menu = null
