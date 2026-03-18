extends Node

@export var project_panel: Control
@export var graph_panel: Control
@export var studio_panel: Control

var active_panel: Control = null
var panel_targets := {}   # stores editor positions


func _ready():
	_setup_panel(project_panel)
	_setup_panel(graph_panel)
	_setup_panel(studio_panel)


func _setup_panel(panel: Control):

	panel.set_anchors_preset(Control.PRESET_CENTER)

	# remember where the panel was placed in the editor
	panel_targets[panel] = panel.position

	panel.visible = false


func toggle_panel(panel: Control):

	if active_panel == panel:
		close_panel(panel)
		active_panel = null
		return

	if active_panel:
		close_panel(active_panel)

	open_panel(panel)
	active_panel = panel


func open_panel(panel: Control):

	panel.visible = true

	var screen_h := get_viewport().get_visible_rect().size.y
	var target = panel_targets[panel]

	# start below screen but keep X offset
	panel.position = Vector2(target.x, target.y + screen_h)

	var tween := create_tween()
	tween.tween_property(panel, "position", target, 0.25)\
		.set_trans(Tween.TRANS_CUBIC)\
		.set_ease(Tween.EASE_OUT)


func close_panel(panel: Control):

	var screen_h := get_viewport().get_visible_rect().size.y
	var target = panel_targets[panel]

	var tween := create_tween()
	tween.tween_property(panel, "position", Vector2(target.x, target.y + screen_h), 0.2)

	tween.finished.connect(func():
		panel.visible = false
	)
