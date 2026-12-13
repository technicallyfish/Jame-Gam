extends Panel

@export var restart_button: Button
@export var main_menu_button: Button
@export var options_button: Button
@export var resume_button: Button

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	restart_button.pressed.connect(_on_restart_button_pressed)
	main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	options_button.pressed.connect(_on_options_button_pressed)
	resume_button.pressed.connect(_on_resume_button_pressed)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
