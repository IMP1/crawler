extends Control

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"open_menu") and visible:
		hide()
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		get_tree().paused = false
		get_viewport().set_input_as_handled()
