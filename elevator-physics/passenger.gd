extends CharacterBody2D

signal delivered
signal boarded
signal disappeared

@export var current_floor = 1
@export var target_floor = 2
@export var walk_speed = 350.0
@export var multiplier_penalty = 0.0
@export var speech_clocks = false 

@export var clock_container: BoxContainer
@export var clock_texture: TextureRect 
@export var clock_sprites: Array[Texture2D]

@onready var speech = $speech_text
@onready var left_texture = $passenger_sprite_left
@onready var right_texture = $passenger_sprite_right


var is_boarding = false
var is_riding = false
var is_exiting = false
var ride_spot = null
var exit_target_x = 0.0

#var clocks = ["🕐", "🕑", "🕒", "🕓", "🕔", "🕕", "🕖", "🕗", "🕘", "🕙"]

func _ready() -> void:
	add_to_group("passengers")
	left_texture.visible = true
	right_texture.visible = false
	speech.visible = false
	clock_texture.visible = false
	
func board_elevator(elevator: CharacterBody2D, standing_spot: Node2D) -> void:
	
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
	if speech_clocks:
		clock_texture.visible = false
		speech.text = "^-^"
	else:
		speech.text = "Thanks."
	reparent(world_parent)
	$passenger_box.set_deferred("disabled", false)
	
	delivered.emit()

func _process(delta: float) -> void:
	if is_boarding and ride_spot:
		position.x = move_toward(position.x, ride_spot.position.x, walk_speed * delta)
		if absf(position.x - ride_spot.position.x) < 2.0:
			position.x = ride_spot.position.x
			speech.visible = true
			if speech_clocks:
				#speech.text = clocks[target_floor - 1]
				clock_texture.visible = true
				speech.text = " "
				clock_texture.texture = clock_sprites[target_floor - 1]
			else: 
				speech.text = "Floor " + str(target_floor)
			is_boarding = false
			is_riding = true
			right_texture.visible = true
			left_texture.visible = false
			boarded.emit()
	
	elif is_exiting:
		global_position.x = move_toward(global_position.x, exit_target_x, walk_speed * delta)
		if absf(global_position.x - exit_target_x) < 2.0:
			disappeared.emit()
			queue_free()
