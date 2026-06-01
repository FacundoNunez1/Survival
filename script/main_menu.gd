extends Node2D
func _on_play_pressed():
	print("Play pulsado")
	get_tree().change_scene_to_file("res://scenes/game.tscn")


#func _on_settings_pressed() -> void:
	#$CenterContainer/MainButtons.visible = false
	#$CenterContainer/SettingsMenu.visible = true
#
#
#func _on_creddits_pressed() -> void:
	#$CenterContainer/MainButtons.visible = false
	#$CenterContainer/CreditsMenu.visible = true


func _on_quit_pressed()-> void:
	print("quit pulsado")
	get_tree().quit()


#func _on_back_pressed() -> void:
	#$CenterContainer/MainButtons.visible = true
	#$CenterContainer/SettingsMenu.visible = false
	#$CenterContainer/CreditsMenu.visible = false
#
#
#func _on_fullscreen_toggled(toggled_on: bool) -> void:
	#if toggled_on:
		#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	#else:
		#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
