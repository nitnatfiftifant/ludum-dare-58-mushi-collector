extends Control

var is_open:bool = false : set = open_close

@onready var info = $Info

func _ready() -> void:
	info.hide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEvent:
		if event.is_action_pressed("collection_menu"):
			is_open = !is_open

func open_close(value):
	info.hide()
	is_open = value
	if is_open:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		hide()
		get_tree().paused = false
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		show()
		get_tree().paused = true

func _process(delta: float) -> void:
	info.position = get_viewport().get_mouse_position()

func info_open(data: DataMushi):
	#info.show()
	info.get_child(0).get_child(0).text = data.name
	info.get_child(0).get_child(1).text = data.description

func info_close(data: DataMushi):
	info.hide()
