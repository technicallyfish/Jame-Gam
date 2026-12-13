extends Node2D

signal all_passengers_gone

@export var elevator: CharacterBody2D
@export var prompt_label: Label
@export var normal_passenger_scene: PackedScene
@export var heavy_passenger_scene: PackedScene
@export var slow_passenger_scene: PackedScene

@export var quota_label: Label
@export var queue_label: HBoxContainer
@export var timer_label: Label

var x_pos: float = 500.0
var floor_height: float = 2080.0
var first_floor_y: float = 0.0

var step = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	elevator.speed_multiplier = 2.0
	advance_tutorial()
	quota_label.visible = false
	queue_label.visible = false
	timer_label.visible = false

func advance_tutorial() -> void:
	step += 1
	
	match step:
		1: 
			prompt_label.text = "You are an elevator.\nRIGHT CLICK to acknowledge."
			while is_inside_tree() and not Input.is_action_just_pressed("proceed"):
				await get_tree().process_frame
			if not is_inside_tree():
				return
			advance_tutorial()
		2:
			prompt_label.text = "Press SPACE near a floor to stop and open your doors."
			var spawned_passenger = spawn_scripted_passenger(normal_passenger_scene, 1, 2)
			await spawned_passenger.boarded
			prompt_label.text = "Press SPACE again to close doors."
			while is_inside_tree() and elevator.is_snapped:
				await get_tree().process_frame
			if not is_inside_tree():
				return
			prompt_label.text = "W / S to move between floors when doors closed."
		3:
			prompt_label.text = "Heavy passengers slow you down... in both directions (despite gravity...)"
			spawn_scripted_passenger(heavy_passenger_scene, 2, 4)
		4:
			prompt_label.text = "Some passengers move slower... just be patient."
			spawn_scripted_passenger(slow_passenger_scene, 4, 7)
		5:
			prompt_label.text = "Those are the basics. Keep an eye out for other passengers."
			
			await all_passengers_gone
			elevator.return_to_lobby()
			prompt_label.text = "Sending you to lobby to start your first shift.\nGood luck."
			await elevator.returned_to_lobby
			get_tree().change_scene_to_file("res://levels.tscn")

func spawn_scripted_passenger(scene: PackedScene, start_floor: int, target_floor: int) -> Node2D:
	var new_passenger = scene.instantiate()
	new_passenger.disappeared.connect(_on_passenger_disappeared)
	
	new_passenger.current_floor = start_floor
	new_passenger.target_floor = target_floor
	
	var floor_y := first_floor_y + ((start_floor - 1) * floor_height * -1.0)
	new_passenger.position = Vector2(x_pos, floor_y)
	
	new_passenger.delivered.connect(advance_tutorial)
	get_parent().call_deferred("add_child", new_passenger)
	return new_passenger
	
func _on_passenger_disappeared() -> void:
		all_passengers_gone.emit()
