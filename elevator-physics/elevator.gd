extends CharacterBody2D

signal returned_to_lobby

const base_max_speed = 1500.0
const base_accel = 1600.0

@export var speed_multiplier = 11.0 # let's crank to 11

var floor_height = 2080.0 # 1 tile = 80px
var first_floor_y = 0.0 
var snap_range = 500.0 # game test this.... is it too hard at 11... (6.25 tiles)
var snap_speed = 500.0 

var is_snapped = false
var target_floor = 0.0

@onready var boarding_zone: Area2D = $boarding_area
@onready var passenger_spot: Marker2D = $passenger_spot
@onready var locked_x: float = position.x

var current_passenger: Node2D = null
var exiting_passenger: Node2D = null 

var returning_to_lobby: bool = false
var menu_open: bool = false

@export var mc: CharacterBody2D
var is_ending: bool = false

@export var elevator_ding: AudioStreamPlayer2D

func return_to_lobby() -> void:
	returning_to_lobby = true
	is_snapped = false
	velocity.y = 0.0

func _physics_process(delta: float) -> void:
	if is_ending:
		return
	
	if mc != null: # mc doesn't exist on levels scene 
		if mc.instructions_ui.visible == true:
			return
	
	if menu_open:
		return
	
	if returning_to_lobby:
		is_snapped = false
		velocity.y = 0.0
		var return_speed = base_max_speed * speed_multiplier
		position.y = move_toward(position.y, first_floor_y, return_speed * delta)
		
		if is_equal_approx(position.y, first_floor_y):
			position.y = first_floor_y
			returning_to_lobby = false
			returned_to_lobby.emit()
		return
	
	var doors_open := false
	if current_passenger != null and current_passenger.is_boarding:
		doors_open = true
	if exiting_passenger != null and is_instance_valid(exiting_passenger) and exiting_passenger.is_exiting:
		doors_open = true
	
	if Input.is_action_just_pressed("stop"):
		if is_snapped:
			if not doors_open:
				is_snapped = false
		else:
			snap_closest_floor()
			elevator_ding.play() 
	
	if is_snapped:
		velocity.y = 0.0
		position.y = move_toward(position.y, target_floor, snap_speed * delta)
		if is_equal_approx(position.y, target_floor):
			handle_passengers()
		return
	
	var direction := Input.get_axis("move_up", "move_down")
	
	var penalty := 0.0
	if current_passenger != null and (current_passenger.is_boarding or current_passenger.is_riding):
		penalty = current_passenger.multiplier_penalty
	var effective_multiplier := maxf(speed_multiplier - penalty, 0.5)
	
	var current_max_speed = base_max_speed * effective_multiplier
	var current_accel = base_accel * effective_multiplier
	
	if direction:
		velocity.y = move_toward(velocity.y, direction * current_max_speed, current_accel * delta)
	else:
		velocity.y = move_toward(velocity.y, 0, current_accel * delta)

	move_and_slide()

func snap_closest_floor() -> void:
	var closest_y = snappedf(position.y - first_floor_y, floor_height) + first_floor_y
	var dist = absf(position.y - closest_y)
	
	if dist <= snap_range:
		target_floor = closest_y
		is_snapped = true

func handle_passengers() -> void:
	var landed_floor = roundi(absf(position.y - first_floor_y) / floor_height) + 1
	
	if landed_floor == 11 and not is_ending:
		start_ending()
		return
	
	if current_passenger != null and current_passenger.is_riding:
		if landed_floor == current_passenger.target_floor:
			current_passenger.exit_elevator(get_parent(), global_position.x + 1000.0)
			current_passenger = null
			return
	
	if current_passenger == null:
		for body in boarding_zone.get_overlapping_bodies():
			if body.has_method("board_elevator") and body.current_floor == landed_floor:
				current_passenger = body
				body.board_elevator(self, passenger_spot)
				break
				
func start_ending() -> void:
	is_ending = true
	mc.exit_elevator(get_parent(), global_position.x + 1500.0)
