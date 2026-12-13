extends Timer

@export var countdown: AudioStreamPlayer
@export var game_over: AudioStreamPlayer
@export var fail_ui: Panel

const warning = 10.0
var has_played = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_stopped(): 
		if countdown.playing:
			countdown.stop()
		if fail_ui.visible and not has_played:
			game_over.play()
			has_played = true
			
		return
	if time_left <= warning:
		if not countdown.playing:
			countdown.play()
		var urgency = 1.0 - (time_left/warning)
		countdown.pitch_scale = lerp(1.0, 4.5, urgency)
	else:
		if countdown.playing:
			countdown.stop()
			countdown.pitch_scale = 1.0
			has_played = false
