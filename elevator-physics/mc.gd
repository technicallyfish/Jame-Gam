extends CharacterBody2D

@export var instructions_ui: Panel
@export var ok_button: Button

@export var game_complete_ui: Panel
@export var main_menu_button: Button
@export var restart_button: Button
@export var mc_sprite: Sprite2D
@export var left_texture: Texture2D
@export var right_texture: Texture2D

@export var elevator_sprite: Sprite2D 
@export var unpossessed_elevator: Texture2D
@export var camera: Camera2D

const SPEED = 500.0
const SLOW_SPEED = 100.0
var exit_target_x = 0.0
var is_exiting = false
var camera_attached = false

func _ready() -> void:
	instructions_ui.visible = true
	ok_button.pressed.connect(_on_ok_button_pressed)
	main_menu_button.pressed.connect(_on_main_menu_button_pressed)
	restart_button.pressed.connect(_on_restart_button_pressed)
	
	game_complete_ui.visible = false
	mc_sprite.visible = false
	$mc_box.set_deferred("disabled", true)

func _on_ok_button_pressed() -> void:
	instructions_ui.visible = false
	
func exit_elevator(world_parent: Node, exit_x: float) -> void:
	if is_exiting:
		return
	mc_sprite.visible = true
	elevator_sprite.texture = unpossessed_elevator
	camera_attached = false
	exit_target_x = exit_x
	reparent(world_parent)
	$mc_box.set_deferred("disabled", false)
	
	#camera.offset.x = 0.0
	#camera.position.x = 0.0
	
	var hesitate_x := global_position.x + 300.0
	
	while absf(global_position.x - hesitate_x) > 2.0:
		global_position.x = move_toward(global_position.x, hesitate_x, SLOW_SPEED * get_process_delta_time())
		await get_tree().process_frame
	mc_sprite.texture = left_texture
	await get_tree().create_timer(1.0).timeout
	mc_sprite.texture = right_texture
	is_exiting = true

func _process(delta: float) -> void:
	if is_exiting:
		global_position.x = move_toward(global_position.x, exit_target_x, SPEED * delta)
		
		if not camera_attached:
			var camera_center = camera.get_screen_center_position().x
			if global_position.x >= camera_center:
				camera_attached = true
				camera.reparent(self, true)
				camera.position.x = 0.0
				camera.offset.x = 0.0
		
		if absf(global_position.x - exit_target_x) < 2.0:
			mc_sprite.visible = false
			game_complete_ui.visible = true

func _on_main_menu_button_pressed() -> void:
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _on_restart_button_pressed() -> void:
	get_tree().change_scene_to_file("res://levels.tscn")
