extends TextureButton

@export var ui_manager : Node
@export var panel : Control

func _pressed():
	ui_manager.toggle_panel(panel)