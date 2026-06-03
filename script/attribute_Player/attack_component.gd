extends Node
class_name AttackComponent

const sword_slash_preload = preload("res://scenes/sword_slash.tscn")

@export var slash_time: float = 0.2
@export var sword_return_time: float = 0.5
@export var weapon_damage: float = 1.0

var can_slash: bool = true
var body: CharacterBody2D

func init(parent: CharacterBody2D):
	body = parent

func try_attack(anim_player: AnimationPlayer):
	if can_slash:
		anim_player.speed_scale = anim_player.get_animation("slash").length / slash_time
		anim_player.play("slash")
		can_slash = false

func spawn_slash():
	var sword_slash_var = sword_slash_preload.instantiate()
	sword_slash_var.global_position = body.global_position
	var anim_player = sword_slash_var.get_node("Sprite2D/AnimationPlayer")
	anim_player.speed_scale = anim_player.get_animation("slash").length / slash_time
	sword_slash_var.get_node("Sprite2D").flip_v = (
		body.get_global_mouse_position().x <= body.global_position.x
	)
	sword_slash_var.weapon_damage = weapon_damage
	body.get_parent().add_child(sword_slash_var)

func on_animation_finished(anim_name: StringName, anim_player: AnimationPlayer):
	if anim_name == "slash":
		anim_player.speed_scale = anim_player.get_animation("return_sword").length / sword_return_time
		anim_player.play("return_sword")
	else:
		can_slash = true
