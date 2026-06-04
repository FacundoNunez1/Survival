extends CharacterBody2D

var health: float = 3.0
var target: CharacterBody2D
var speed := 80.0
var stunned = false
var damage_timer: Timer

func _ready() -> void:
	add_to_group("enemy")
	target = get_tree().get_first_node_in_group("player")
	damage_timer = Timer.new()
	damage_timer.wait_time = 1.0
	damage_timer.one_shot = true
	add_child(damage_timer)

func _physics_process(delta):
	var player = get_tree().get_first_node_in_group("player")
	if player and $Area2D.overlaps_body(player) and damage_timer.is_stopped():
		target.take_damage(1.0)
		damage_timer.start()
	if stunned:
		velocity = velocity.lerp(Vector2.ZERO, 0.1)
		move_and_slide()
		return
	if target:
		var direction = (target.position - position).normalized()
		velocity = direction * speed
		$Sprite2D.look_at(target.position)
		move_and_slide()

func take_damage(weapon_damage: float):
	var critical_hit := randi_range(0, 3) == 1
	var damage := weapon_damage * (2.0 if critical_hit else 1.0)
	$DamageNumberSpawner.spawn_label(damage, critical_hit)
	$Sprite2D/AnimationPlayer.play("Take_damage")
	stunned = true
	health -= damage
	var knockback_dir = (global_position - target.global_position).normalized()
	velocity = knockback_dir * 500.0
	await get_tree().create_timer(0.5).timeout
	stunned = false
	if health <= 0:
		get_tree().get_first_node_in_group("game").add_score()
		spawn_orb()
		get_tree().get_first_node_in_group("game").add_score()
		queue_free()
func spawn_orb():
	var orb = preload("res://scenes/orb.tscn").instantiate()
	orb.global_position = global_position
	get_tree().current_scene.add_child(orb)
