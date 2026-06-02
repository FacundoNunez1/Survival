extends CharacterBody2D

var health: float = 3.0
var target: CharacterBody2D
var speed := 80.0
var stunned = false
var can_damage: bool = true
var player_inside: bool = false

func _ready() -> void:
	add_to_group("enemy")
	target = get_tree().get_first_node_in_group("player")

func _physics_process(delta):
	if player_inside and can_damage:
		can_damage = false
		target.take_damage(1.0)
		await get_tree().create_timer(1.0).timeout
		can_damage = true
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
	$CollisionShape2D.set_deferred("disabled", true)
	health -= damage
	var knockback_dir = (global_position - target.global_position).normalized()
	velocity = knockback_dir * 500.0
	await get_tree().create_timer(0.5).timeout
	stunned = false
	$CollisionShape2D.set_deferred("disabled", false)
	if health <= 0:
		get_tree().get_first_node_in_group("game").add_score()
		queue_free()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_inside = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_inside = false
