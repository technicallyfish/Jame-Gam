extends CharacterBody2D


const base_max_speed = 1500.0
const base_accel = 1600.0
const base_decel = 2000.0 

@export var speed_multiplier = 11.0 # let's crank to 11

var floor_height = 2080.0 # 1 tile = 80px
var first_floor_y = 0.0
var snap_range = 500.0 # game test this.... is it too hard at 11... (6.25 tiles)
var snap_speed = 500.0 

var is_snapped = false
var target_floor = 0.0

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("stop"):
		if is_snapped:
			is_snapped = false
		else:
			snap_closest_floor()
	
	if is_snapped:
		velocity.y = 0.0
		position.y = move_toward(position.y, target_floor, snap_speed * delta)
		return

	var direction := Input.get_axis("move_up", "move_down")
	
	var current_max_speed = base_max_speed * speed_multiplier
	var current_accel = base_accel * speed_multiplier
	#var current_decel = base_decel * speed_multiplier
	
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
