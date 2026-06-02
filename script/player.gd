extends CharacterBody2D


const sword_slash_preload = preload("res://scenes/sword_slash.tscn")
var current_look_dir = "right"
var can_slash: bool = true

@export var slash_time: float = 0.2
@export var sword_return_time: float = 0.5
@export var weapon_damage: float = 1.0

const move_speed := 125.0
func _ready() -> void:
	add_to_group("player")

func _physics_process(delta):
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

		anim_player.speed_scale = (
			anim_player.get_animation("slash").length / slash_time
		)

		anim_player.play("slash")
		can_slash = false

func spawn_slash():
	var sword_slash_var = sword_slash_preload.instantiate()

	sword_slash_var.global_position = global_position

	var anim_player = sword_slash_var.get_node("Sprite2D/AnimationPlayer")

	anim_player.speed_scale = (
		anim_player.get_animation("slash").length / slash_time
	)

	sword_slash_var.get_node("Sprite2D").flip_v = (
		get_global_mouse_position().x <= global_position.x
	)

	sword_slash_var.weapon_damage = weapon_damage

	get_parent().add_child(sword_slash_var)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	var anim_player = $Sprite2D/sword/AnimationPlayer

	if anim_name == "slash":
		anim_player.speed_scale = (
			anim_player.get_animation("return_sword").length
			/ sword_return_time
		)

		anim_player.play("return_sword")
	else:
		can_slash = true
