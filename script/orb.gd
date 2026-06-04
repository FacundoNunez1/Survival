extends Area2D

var exp_value: int = 10
var move_speed := 150.0
var target: CharacterBody2D
var attract_range := 100.0
var is_attracted := false

func _ready():
	$Sprite2D.texture = preload("res://assets/exp.png")
	target = get_tree().get_first_node_in_group("player")
	body_entered.connect(_on_body_entered)

func _physics_process(delta):
	if not target:
		return
	var distance = global_position.distance_to(target.global_position)
	if distance < attract_range:
		is_attracted = true
	if is_attracted:
		var direction = (target.global_position - global_position).normalized()
		global_position += direction * move_speed * delta

func _on_body_entered(body: Node2D):
	print("orb tocado por: ", body.name)
	if body.is_in_group("player"):
		body.add_exp(exp_value)
		queue_free()
