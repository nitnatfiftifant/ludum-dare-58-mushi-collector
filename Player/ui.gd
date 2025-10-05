extends Control

@onready var pause_menu: Control = $PauseMenu
@onready var collections_panel: Control = $CollectionsPanel

func _ready() -> void:
	pause_menu.hide()
	collections_panel.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
