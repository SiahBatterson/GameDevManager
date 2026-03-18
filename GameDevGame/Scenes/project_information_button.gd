extends TextureButton

@export var PI: Control
@export var Graph_: Control
@export var is_graph: bool

var toggle_on = false
var original_position : Vector2

func _ready():
	var screen = get_screen()
	original_position = screen.position


func summon_information():

	var screen = get_screen()

	if !is_graph:
		screen.setup_project_information()

	toggle_on = !toggle_on

	var target_position

	if toggle_on:
		target_position = get_center_position(screen)
	else:
		target_position = original_position

	var tween = create_tween()
	tween.tween_property(screen, "position", target_position, 0.25)\
		.set_trans(Tween.TRANS_SINE)\
		.set_ease(Tween.EASE_OUT)


func get_center_position(node: Control) -> Vector2:
	var viewport_size = get_viewport_rect().size
	var node_size = node.size

	# force anchors so math is correct
	node.set_anchors_preset(Control.PRESET_TOP_LEFT)

	return (viewport_size - node_size) * 0.5


func get_screen() -> Control:
	return Graph_ if is_graph else PI