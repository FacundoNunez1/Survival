extends Node2D

var time_left: float = 60.0
var score: int = 0


func _ready():
	$Timer.wait_time = 1.0
	$Timer.start()
	$Timer.timeout.connect(_on_timer_timeout)
	update_label()
	update_score()
	add_to_group("game")

func _on_timer_timeout():
	time_left -= 1.0
	update_label()
	if time_left <= 0:
		$Timer.stop()
		print("Tiempo terminado")

func update_label():
	$HUD/TimerLabel.text = "Tiempo: %d" % time_left
	
func update_score():
	$HUD/ScoreLabel.text = "Score: %d" % score

func add_score():
	score += 1
	update_score()
