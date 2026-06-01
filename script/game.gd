extends Node2D

const enemy_scene = preload("res://scenes/enemy.tscn")

const MAX_ENEMIES := 10

func _ready():
	for i in range(MAX_ENEMIES):
		spawn_enemy()

func spawn_enemy():
	if enemy_scene == null:
		push_error("No se asignó enemy_scene en el Inspector")
		return

	var enemy = enemy_scene.instantiate()
	add_child(enemy)

	enemy.global_position = Vector2(
		randf_range(100, 1000),
		randf_range(100, 600)
	)

	enemy.tree_exited.connect(_on_enemy_died)

func _on_enemy_died():
	if !is_inside_tree():
		return

	await get_tree().create_timer(1.0).timeout

	if !is_inside_tree():
		return

	spawn_enemy()
