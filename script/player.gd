extends CharacterBody2D

@onready var dash_component: DashComponent = $DashComponent
@onready var attack_component: AttackComponent = $AttackComponent
@onready var health_component: HealthComponent = $HealthComponent
var dash_trail: Line2D

const move_speed := 125.0
var current_look_dir = "right"
var experience: int = 0

func _ready() -> void:
	add_to_group("player")
	dash_component.init(self)
	attack_component.init(self)
	dash_component.dash_progress.connect(_on_dash_progress)
	health_component.health_changed.connect(_on_health_changed)
	health_component.died.connect(_on_died)
	await get_tree().process_frame
	update_health_bar(health_component.health)
	dash_trail = get_parent().get_node("DashTrail")
	dash_component.dash_started.connect(func(): dash_trail.activate(self))
	dash_component.dash_ended.connect(func(): dash_trail.deactivate())

func _physics_process(_delta):
	dash_component.process(_delta)
	if dash_component.is_dashing:
		move_and_slide()
		return
	var input := Vector2(
		Input.get_action_strength("right") - Input.get_action_strength("left"),
		Input.get_action_strength("down") - Input.get_action_strength("up")
	).normalized()
	velocity = input * move_speed
	move_and_slide()
	if current_look_dir == "right" and get_global_mouse_position().x < global_position.x:
		$Sprite2D/flip_anim.play("look_left")
		current_look_dir = "left"
	elif current_look_dir == "left" and get_global_mouse_position().x > global_position.x:
		$Sprite2D/flip_anim.play("look_right")
		current_look_dir = "right"
	if get_global_mouse_position().y > global_position.y:
		$Sprite2D/sword.show_behind_parent = false
		$Sprite2D.frame = 0
	else:
		$Sprite2D/sword.show_behind_parent = true
		$Sprite2D.frame = 1
	if Input.is_action_just_pressed("attack"):
		attack_component.try_attack($Sprite2D/sword/AnimationPlayer)

func take_damage(damage: float):
	health_component.take_damage(damage)

func _on_health_changed(new_health: float):
	update_health_bar(new_health)

func _on_died():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_dash_progress(value: float):
	var game = get_tree().get_first_node_in_group("game")
	if game:
		var bar = game.get_node("HUD/DashBar")
		if bar:
			bar.value = clamp(value, 0.0, 1.0)

func update_health_bar(new_health: float):
	var game = get_tree().get_first_node_in_group("game")
	if game:
		var bar = game.get_node("HUD/HealthLabel")
		if bar:
			bar.value = new_health

func spawn_slash():
	attack_component.spawn_slash()
	
func add_exp(amount: int):
	experience += amount
	print("EXP: ", experience)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	attack_component.on_animation_finished(anim_name, $Sprite2D/sword/AnimationPlayer)
