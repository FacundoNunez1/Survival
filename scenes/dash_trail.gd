extends Line2D

var player: CharacterBody2D
var is_active := false
var max_points := 15

func _ready():
	width = 8.0
	default_color = Color(1, 1, 1, 0.6)

func activate(target: CharacterBody2D):
	player = target
	is_active = true
	clear_points()

func deactivate():
	is_active = false

func _process(_delta):
	if is_active and player:
		add_point(player.global_position)
		if get_point_count() > max_points:
			remove_point(0)
	elif get_point_count() > 0:
		remove_point(0)
