extends Node2D

@export var elevator: CharacterBody2D
@export var max_levels: int = 11
@export var level = 1

@export var initial_multiplier: float = 1.0
@export var multiplier_inc: float = 1.0

@export var passsenger_scene: PackedScene
@export var total_passengers: int = 5
@export var min_spawn_count: int = 1
@export var max_spawn_count: int = 3
@export var spawn_x: float = 500.0

@export var total_floors: int = 10
@export var floor_height: float = 2080.0
@export var first_floor_y: float = 0.0
@export var floors_negative_y: bool = true

var spawned_count: int = 0
var delivered_count: int = 0

@export var queue_label: Label

func _process(_delta: float) -> void:
	update_queue_display()

func update_queue_display() -> void:
	if queue_label == null:
		return
		
	var floor_counts := {}

	for passenger in get_tree().get_nodes_in_group("passengers"):
		if not passenger.is_boarding and not passenger.is_riding and not passenger.is_exiting:
			var floor: int = passenger.current_floor
			floor_counts[floor] = floor_counts.get(floor, 0) + 1
	
	if floor_counts.is_empty():
		queue_label.text = "WAITING:\nNone"
		return
	
	# sorting
	var floors := floor_counts.keys()
	floors.sort()
	floors.reverse()
	
	var lines: Array[String] = ["WAITING:"]
	for floor in floors:
		lines.append("Floor " + str(floor) + ": " + str(floor_counts[floor]))
		
	queue_label.text = "\n".join(lines)

func _ready() -> void: 
	start_level(level) 

func start_level(level_number: int) -> void:
	level = level_number
	total_passengers = level_number
	spawned_count = 0
	delivered_count = 0
	
	if elevator != null:
		elevator.speed_multiplier = initial_multiplier + ((level - 1) * multiplier_inc)
	
	spawn_random_wave()

func spawn_random_wave() -> void:
	var remaining_passengers := total_passengers - spawned_count
	if remaining_passengers <= 0:
		return # level passed
	
	var wave_count := mini(randi_range(min_spawn_count, max_spawn_count), remaining_passengers)
	
	for i in range (wave_count):
		spawn_passenger(spawn_x + (i * 150.0))

func spawn_passenger(x_pos: float) -> void:
	if passsenger_scene == null:
		return
		
	spawned_count += 1
	var new_passenger = passsenger_scene.instantiate()
	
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
	
	var direction_sign := -1.0 if floors_negative_y else 1.0 # ***
	var floor_y := first_floor_y + ((start_floor - 1) * floor_height * direction_sign)
	
	new_passenger.position = Vector2(x_pos, floor_y)
	
	new_passenger.delivered.connect(_on_passenger_delivered)
	get_parent().call_deferred("add_child", new_passenger)
	
func _on_passenger_delivered() -> void:
	if not is_inside_tree():
		return
		
	delivered_count += 1
	print("Delivered: ", delivered_count, " / ", total_passengers)
	
	if delivered_count >= total_passengers:
		if level < max_levels:
			print("next level...")
			await get_tree().create_timer(1.5).timeout
			start_level(level + 1)
		else:
			print("YOU BEAT ALL 11 LEVELS!")
	else:
		spawn_random_wave()
