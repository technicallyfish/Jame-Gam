extends CharacterBody2D

signal delivered

@export var current_floor = 1
@export var target_floor = 2
@export var walk_speed = 350.0

@onready var speech = %speech_text

var is_boarding = false
var is_riding = false
var is_exiting = false
var ride_spot = null
var exit_target_x = 0.0

func _ready() -> void:
	add_to_group("passengers")
		
func board_elevator(elevator: CharacterBody2D, standing_spot: Node2D) -> void:
	if not elevator.passenger_exited.is_connected(_on_exited):
		elevator.passenger_exited.connect(_on_exited, CONNECT_ONE_SHOT)
	
	if is_boarding or is_riding:
		return
	is_boarding = true
	ride_spot = standing_spot
	$passenger_box.set_deferred("disabled", true)
	reparent(elevator)
	
func exit_elevator(world_parent: Node, exit_x: float) -> void:
	is_riding = false
	is_exiting = true
	exit_target_x = exit_x
	speech.text = "Thanks."
	reparent(world_parent)
	$passenger_box.set_deferred("disabled", false)

func _process(delta: float) -> void:
	if is_boarding and ride_spot:
		position.x = move_toward(position.x, ride_spot.position.x, walk_speed * delta)
		if absf(position.x - ride_spot.position.x) < 2.0:
			position.x = ride_spot.position.x
			speech.text = "Floor " + str(target_floor)
			is_boarding = false
			is_riding = true
	
	elif is_exiting:
		global_position.x = move_toward(global_position.x, exit_target_x, walk_speed * delta)
		if absf(global_position.x - exit_target_x) < 2.0:
			#delivered.emit()
			queue_free()
			
func _on_exited() -> void:
	if is_exiting:
		delivered.emit()
