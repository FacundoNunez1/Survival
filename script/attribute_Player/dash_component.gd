extends Node
class_name DashComponent

signal dash_progress(value)

@export var dash_speed: float = 400.0
@export var dash_duration: float = 0.2
@export var dash_cooldown: float = 1.0
@export var double_tap_threshold: float = 0.3

signal dash_started
signal dash_ended

var is_dashing := false
var can_dash := true
var last_tap_time := {}
var dash_timer_current := 0.0
var body: CharacterBody2D

func init(parent: CharacterBody2D):
	body = parent

func process(delta):
	if !can_dash:
		dash_timer_current += delta
		dash_progress.emit(dash_timer_current / dash_cooldown)
	check_dash()

func check_dash():
	for action in ["left", "right", "up", "down"]:
		if Input.is_action_just_pressed(action):
			if last_tap_time.has(action) and Time.get_ticks_msec() - last_tap_time[action] < double_tap_threshold * 1000:
				if can_dash:
					start_dash(action)
			last_tap_time[action] = Time.get_ticks_msec()

func start_dash(direction: String):
	is_dashing = true
	can_dash = false
	dash_timer_current = 0.0
	dash_progress.emit(0.0)
	dash_started.emit()
	var dash_dir := Vector2.ZERO
	match direction:
		"left": dash_dir = Vector2.LEFT
		"right": dash_dir = Vector2.RIGHT
		"up": dash_dir = Vector2.UP
		"down": dash_dir = Vector2.DOWN
	body.velocity = dash_dir * dash_speed
	await body.get_tree().create_timer(dash_duration).timeout
	is_dashing = false
	dash_ended.emit()
	await body.get_tree().create_timer(dash_cooldown).timeout
	can_dash = true
	dash_progress.emit(1.0)
