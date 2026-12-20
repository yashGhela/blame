extends CanvasLayer




func _process(delta: float) -> void:
	if visible==true:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		Engine.time_scale=0.0
		



func _on_button_pressed() -> void:
	get_tree().reload_current_scene()
	Engine.time_scale=1.0
