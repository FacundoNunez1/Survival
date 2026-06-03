extends Node
class_name HealthComponent

signal died
signal health_changed(new_health)

@export var max_health: float = 10.0
var health: float = 0.0
var invincible: bool = false

func _ready() -> void:
	health = max_health

func take_damage(damage: float):
	if invincible:
		return
	health -= damage
	health_changed.emit(health)
	invincible = true
	await get_tree().create_timer(0.5).timeout
	invincible = false
	if health <= 0:
		died.emit()
