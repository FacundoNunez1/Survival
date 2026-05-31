extends CharacterBody2D

var health: float = 3.0

@onready var target = $"../Player"

var speed := 80.0
var stunned = false
#comprueba la direccion el player y si lo golpea se stuena unos segundo
func _physics_process(delta):
	if stunned:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	if target:
		var direction = (target.position - position).normalized()
#
		velocity = direction * speed
#
		$Sprite2D.look_at(target.position)
		
		move_and_slide()

func _ready() -> void:
	add_to_group("enemy")
#comprueba si fue golpeado y se stuena - baja la vida
func take_damage(weapon_damage: float):
	var critical_hit := randi_range(0, 3) == 1
	var damage := weapon_damage * (2.0 if critical_hit else 1.0)
	$DamageNumberSpawner.spawn_label(damage, critical_hit)
	$Sprite2D/AnimationPlayer.play("Take_damage")
	stunned = true
	health -= damage
	await get_tree().create_timer(0.5).timeout
	stunned = false
	if health <= 0:
		queue_free()
