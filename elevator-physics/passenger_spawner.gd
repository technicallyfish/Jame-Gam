extends Node2D

signal all_passengers_gone

@export var elevator: CharacterBody2D

var max_levels: int = 11
@export var level = 1 

var initial_multiplier: float = 1.0
var multiplier_inc: float = 1.0

@export var normal_passsenger_scene: PackedScene
@export var variation_passsenger_scenes: Array[PackedScene]
var total_passengers: int = 5 # lonely obselete 5
var min_spawn_count: int = 1
var max_spawn_count: int = 3
var spawn_x: float = 500.0

var total_floors: int = 10
var floor_height: float = 2080.0
var first_floor_y: float = 0.0

var spawned_count: int = 0
var delivered_count: int = 0

var passenger_gone = false

var time_limit: float = 90.0
@export var timer_label: Label 

@export var queue_container: HBoxContainer
@export var light_on: Texture2D
@export var light_off: Texture2D

@export var quota_label: Label

@onready var level_timer: Timer = $level_timer

@export var next_level_ui: Panel
@export var next_level_button: Button
@export var replay_level_button: Array[Button]
@export var return_label: Label
@export var wait_label: Label
@export var faster_label: Label

@export var win_game_ui: Panel
@export var ending_button: Button

@export var fail_level_ui: Panel

@export var bg_music: AudioStreamPlayer2D

func _process(_delta: float) -> void:
	update_queue_display()
	if not level_timer.is_stopped():
		var mins := int(level_timer.time_left) / 60
		var secs := int(level_timer.time_left) % 60
		timer_label.text = "%d:%02d" % [mins, secs]
	#if queue_label == null:
		#return
		#
	#var floor_counts := {}
#
	#for passenger in get_tree().get_nodes_in_group("passengers"):
		#if not passenger.is_boarding and not passenger.is_riding and not passenger.is_exiting:
			#var floor: int = passenger.current_floor
			#floor_counts[floor] = floor_counts.get(floor, 0) + 1
	#
	#if floor_counts.is_empty():
		#queue_label.text = "WAITING:\nNone"
		#return
	#
	## sorting
	#var floors := floor_counts.keys()
	#floors.sort()
	#floors.reverse()
	#
	#var lines: Array[String] = ["WAITING:"]
	#for floor in floors:
		#lines.append("Floor " + str(floor) + ": " + str(floor_counts[floor]))
		#
	#queue_label.text = "\n".join(lines)

func update_queue_display() -> void:
	var occupied_floors := {}

	for passenger in get_tree().get_nodes_in_group("passengers"):
		if not passenger.is_boarding and not passenger.is_riding and not passenger.is_exiting:
			occupied_floors[passenger.current_floor] = true
			
	var slots := queue_container.get_children()
	for i in range(slots.size()):
		var slot := slots[i] as TextureRect
		var floor_number := i + 1
		if occupied_floors.has(floor_number):
			slot.texture = light_on
		else:
			slot.texture = light_off

func _ready() -> void:
	level_timer.one_shot = true
	level_timer.timeout.connect(_on_timeout)
	
	next_level_ui.visible = false
	next_level_button.pressed.connect(_on_next_level_button_pressed)
	for button in replay_level_button:
		button.pressed.connect(_on_replay_level_button_pressed)
	
	win_game_ui.visible = false
	fail_level_ui.visible = false
	ending_button.pressed.connect(_on_ending_button_pressed)
	
	elevator.returned_to_lobby.connect(_on_elevator_returned_to_lobby)
	
	bg_music.pitch_scale = 1.0
	
	start_level(level) 

func start_level(level_number: int) -> void:
	level = level_number
	total_passengers = level_number
	spawned_count = 0
	delivered_count = 0
	passenger_gone = false
	
	elevator.menu_open = false
	elevator.speed_multiplier = initial_multiplier + ((level - 1) * multiplier_inc)
	
	bg_music.pitch_scale = 1.0 + (0.075 * (level - 1))
	
	level_timer.start(time_limit)
	quota_label.text = "Delivered: %d/%d" % [delivered_count, total_passengers]
	
	spawn_random_wave()

func _on_timeout() -> void: 
	if elevator.current_passenger.is_boarding:
		while elevator.current_passenger.is_boarding:
			await get_tree().process_frame
	
	if elevator.current_passenger.is_exiting:
		while elevator.current_passenger.is_exiting:
			await get_tree().process_frame
	
	elevator.return_to_lobby()
	
	elevator.current_passenger.speech.text = "Oh."
	
	fail_level_ui.visible = true
	for button in replay_level_button:
		button.visible = false
	
func restart_current_level() -> void:
	for passenger in get_tree().get_nodes_in_group("passengers"):
		passenger.queue_free()
	
	elevator.returning_to_lobby = false
	elevator.is_snapped = false
	elevator.velocity.y = 0.0
	elevator.position.y = elevator.first_floor_y
	
	elevator.current_passenger = null
	if "exiting_passenger" in elevator:
		elevator.exiting_passenger = null
	
	start_level(level)

func spawn_random_wave() -> void:
	var remaining_passengers := total_passengers - spawned_count
	if remaining_passengers <= 0:
		return # level passed
	
	var wave_count := mini(randi_range(min_spawn_count, max_spawn_count), remaining_passengers)
	
	for i in range (wave_count):
		spawn_passenger(spawn_x + (i * 150.0))

func spawn_passenger(x_pos: float) -> void:
	spawned_count += 1
	
	var passenger_scene: PackedScene
	if spawned_count == 1 or randf() < 0.40: # *** NORMAL PASSENGER % 
		passenger_scene = normal_passsenger_scene
	else:
		passenger_scene = variation_passsenger_scenes.pick_random()
		
	var new_passenger = passenger_scene.instantiate()
	
	var start_floor: int
	if spawned_count == 1:
		start_floor = 1
	else:
		start_floor = randi_range(1, total_floors)
		
	var end_floor := start_floor
	while end_floor == start_floor:
		end_floor = randi_range(1, total_floors)
		
	new_passenger.current_floor = start_floor
	new_passenger.target_floor = end_floor
	
	var direction := -1.0 # ***
	var floor_y := first_floor_y + ((start_floor - 1) * floor_height * direction)
	
	new_passenger.position = Vector2(x_pos, floor_y)
	
	new_passenger.delivered.connect(_on_passenger_delivered)
	new_passenger.disappeared.connect(_on_passenger_disappeared)
	get_parent().call_deferred("add_child", new_passenger)
	
func _on_passenger_delivered() -> void:
	if not is_inside_tree():
		return
		
	delivered_count += 1
	quota_label.text = "Delivered: %d/%d" % [delivered_count, total_passengers]
	
	if delivered_count >= total_passengers:
		level_timer.stop()
		if level < max_levels:
			next_level_ui.visible = true
			wait_label.visible = true
			return_label.visible = false
			faster_label.visible = false
			next_level_button.visible = false
			for button in replay_level_button:
				button.visible = false
			await all_passengers_gone
			elevator.return_to_lobby()
			return_label.visible = true
		else:
			win_game_ui.visible = true
			elevator.menu_open = true
			await all_passengers_gone
			elevator.return_to_lobby()
	else:
		spawn_random_wave()

func _on_passenger_disappeared() -> void:
	if delivered_count == total_passengers:
		passenger_gone = true
		all_passengers_gone.emit()

func _on_elevator_returned_to_lobby() -> void:
	return_label.visible = false
	wait_label.visible = false
	
	if next_level_ui.visible == true:
		elevator.menu_open = true
		faster_label.visible = true
		next_level_button.visible = true
		for button in replay_level_button:
			button.visible = true
	if fail_level_ui.visible == true:
		elevator.menu_open = true
		for button in replay_level_button:
			button.visible = true

func _on_next_level_button_pressed() -> void:
	next_level_ui.visible = false
	start_level(level + 1)
	
func _on_replay_level_button_pressed() -> void:
	next_level_ui.visible = false
	fail_level_ui.visible = false
	win_game_ui.visible = false
	restart_current_level()

func _on_ending_button_pressed() -> void:
	win_game_ui.visible = false
	elevator.menu_open = false
	get_tree().change_scene_to_file("res://ending.tscn")
