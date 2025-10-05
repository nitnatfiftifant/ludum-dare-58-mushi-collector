class_name Icon extends MarginContainer

@onready var texture: TextureRect = $TextureRect

signal focus_on_collect
signal focus_off_collect

func _on_mouse_entered() -> void:
	focus_on_collect.emit()

func _on_mouse_exited() -> void:
	focus_off_collect.emit()
