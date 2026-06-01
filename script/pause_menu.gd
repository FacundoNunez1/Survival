extends CanvasLayer
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	get_tree().paused = false
	
func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		if get_tree().paused:
			visible = false
			get_tree().paused = false
		else:
			visible =true
			get_tree().paused = true
				
	
func _on_resume_pressed() -> void:
	visible = false
	get_tree().paused = false


func _on_mainmenu_pressed() -> void:
	get_tree().paused = false
	visible = false
	var err = get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
	print(err)


func _on_restart_pressed() -> void:
	print("Reiniciando...")
	get_tree().paused = false
	visible = false
	var err = get_tree().reload_current_scene()
	print("Error:", err)
