extends CharacterBody2D

const sword_slash_preload = preload("res://scenes/sword_slash.tscn")
var current_look_dir = "right"
var can_slash: bool = true
@export var slash_time: float = 0.2
@export var sword_return_time: float = 0.5
@export var weapon_damage: float = 1.0
const move_speed := 125.0
var health: float = 10.0
var invincible: bool = false

@onready var dash_component: DashComponent = $DashComponent

func _ready() -> void:
	add_to_group("player")
	dash_component.init(self)
	dash_component.dash_progress.connect(_on_dash_progress)
	await get_tree().process_frame
	update_health_bar()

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
	if Input.is_action_just_pressed("attack") and can_slash:
		var anim_player = $Sprite2D/sword/AnimationPlayer
		anim_player.speed_scale = anim_player.get_animation("slash").length / slash_time
		anim_player.play("slash")
		can_slash = false

func _on_dash_progress(value: float):
	var game = get_tree().get_first_node_in_group("game")
	if game:
		var bar = game.get_node("HUD/DashBar")
		if bar:
			bar.value = clamp(value, 0.0, 1.0)

func spawn_slash():
	var sword_slash_var = sword_slash_preload.instantiate()
	sword_slash_var.global_position = global_position
	var anim_player = sword_slash_var.get_node("Sprite2D/AnimationPlayer")
	anim_player.speed_scale = anim_player.get_animation("slash").length / slash_time
	sword_slash_var.get_node("Sprite2D").flip_v = (
		get_global_mouse_position().x <= global_position.x
	)
	sword_slash_var.weapon_damage = weapon_damage
	get_parent().add_child(sword_slash_var)

func update_health_bar():
	var game = get_tree().get_first_node_in_group("game")
	if game:
		var bar = game.get_node("HUD/HealthLabel")
		if bar:
			bar.value = health

func take_damage(damage: float):
	if invincible:
		return
	health -= damage
	update_health_bar()
	invincible = true
	await get_tree().create_timer(0.5).timeout
	invincible = false
	if health <= 0:
		die()

func die():
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	var anim_player = $Sprite2D/sword/AnimationPlayer
	if anim_name == "slash":
		anim_player.speed_scale = anim_player.get_animation("return_sword").length / sword_return_time
		anim_player.play("return_sword")
	else:
		can_slash = true
