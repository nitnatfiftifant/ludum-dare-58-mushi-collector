extends Control

var is_open:bool = false : set = open_close

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEvent:
		if event.is_action_pressed("ui_cancel"):
			is_open = !is_open

func open_close(value):
	is_open = value
	if is_open:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		hide()
		get_tree().paused = false
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		show()
		get_tree().paused = true

func _on_continue_button_pressed() -> void:
	is_open = !is_open

func _on_exit_button_pressed() -> void:
	get_tree().quit()
