extends Resource
class_name PlayerStats

@export var max_health: float = 10.0
@export var move_speed: float = 125.0
@export var weapon_damage: float = 1.0
@export var dash_speed: float = 400.0
@export var dash_cooldown: float = 1.0

# stats de nivel
@export var experience: int = 0
@export var level: int = 1
@export var exp_to_next_level: int = 100
