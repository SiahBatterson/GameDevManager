extends Node2D

@onready var line := $Line

var points := []
var max_points := 300
var visual_min_y := 0.0
var visual_max_y := 300.0
var smoothing_speed := 0.05
var window_size := 300

var min_y := 0.0
var max_y := 1.0
var y_padding_factor := 0.05


func _ready():
	# Force Node2D origin to match panel's top-left every time
	position = Vector2.ZERO
	print("GRAPH READY")

	Tools.connect("money_changed", Callable(self, "add_money_point"))
#	Tools.load_money_log()
#	points = Tools.read_money_log()

	if points.size() > 0:
		min_y = points.min()
		max_y = points.max()
	_adjust_padding()
	_update_graph()



func add_money_point(amount: float):
	points.append(amount)
	if points.size() > max_points:
		points.pop_front()

	_adjust_padding(amount)
	_update_graph()


func _adjust_padding(new_value: float = 0.0):
	if points.size() == 0:
		return

	if new_value != null:
		if new_value < min_y:
			min_y = new_value
		if new_value > max_y:
			max_y = new_value
	else:
		min_y = points.min()
		max_y = points.max()

	var range = max_y - min_y
	if range == 0:
		range = 1

	min_y -= range * y_padding_factor
	max_y += range * y_padding_factor

func _process(delta):
	# Keep Node2D graph aligned to its parent Control
	if get_parent() is Control:
		global_position = get_parent().global_position
		position = Vector2.ZERO

func _update_graph():
	if points.is_empty():
		line.points = []
		return
		# Make sure Line2D draws in PANEL space
	line.global_position = Vector2.ZERO
	line.position = Vector2.ZERO

	# Also ensure the Node2D graph root stays pinned to the panel
	position = Vector2.ZERO
	global_position = Vector2.ZERO


	var panel := get_parent()
	var w = panel.size.x
	var h = panel.size.y
	if w < 5 or h < 5:
		return

	var pad_x = 50
	var pad_y = 50
	var graph_w = w - pad_x * 2
	var graph_h = h - pad_y * 2

	# last N raw points
	var display_points_raw = points.slice(max(points.size() - window_size, 0), points.size())
	var num_points = display_points_raw.size()
	if num_points == 0:
		return

	# LOG TRANSFORM (safe)
	var display_points := []
	display_points.resize(num_points)

	for i in range(num_points):
		var v = display_points_raw[i]
		display_points[i] = log(v + 1.0) / log(10.0)

	# vertical scaling from LOG values
	var min_y_val = display_points.min()
	var max_y_val = display_points.max()

	var padding = max((max_y_val - min_y_val) * 0.30, 0.01)
	min_y_val -= padding
	max_y_val += padding

	var dy = max(max_y_val - min_y_val, 0.001)

	# X range fixed
	var x_start = pad_x
	var x_end = pad_x + graph_w

	var out := []
	for i in range(num_points):
		var t = i / float(num_points - 1) if num_points > 1 else 0
		var x = lerp(float(x_start), float(x_end), t)

		var norm = (display_points[i] - min_y_val) / dy
		norm = clamp(norm, 0.0, 1.0)

		var y = pad_y + graph_h - (norm * graph_h)
		out.append(Vector2(x, y))

	line.points = out

	# clear old labels
	for child in get_children():
		if child is Label:
			child.queue_free()

	# label density
	var label_step = 1
	if num_points > 10: label_step = 4
	if num_points > 20: label_step = 6
	if num_points > 30: label_step = 8
	if num_points > 40: label_step = 10
	if num_points > 50: label_step = 10

	# ------------------------------------------------------------
	# DIRECTION LABEL LOGIC (WITH DELAYED CONFIRMATION)
	# ------------------------------------------------------------

	# Remove old labels
	for child in get_children():
		if child is Label:
			child.queue_free()

	if num_points < 2:
		return

	var tolerance := 0.3
	var swap_confirm_steps := 3   # how many steps in the new direction before placing swap label
	var trend_label_steps := 4    # how many steps in one direction before placing a trend label

	var last_dir = 0              # -1 down, +1 up, 0 unknown
	var new_dir_count = 0         # count of consecutive samples in the POTENTIAL new direction
	var trend_count = 0           # count of samples continuing SAME direction

	for i in range(1, num_points):

		var prev = display_points_raw[i - 1]
		var curr = display_points_raw[i]
		var diff = curr - prev

		# normalize direction with tolerance
		var dir = 0
		if abs(diff) >= tolerance:
			dir = 1 if diff > 0 else -1
		else:
			dir = last_dir  # treat tiny changes as same direction

		var place_label = false

		# ---------------------------------------
		# Detect direction change
		# ---------------------------------------
		if last_dir != 0 and dir != last_dir:
			# direction has flipped — start confirming
			new_dir_count += 1
			trend_count = 0  # reset trend counter

			if new_dir_count >= swap_confirm_steps:
				place_label = true
				new_dir_count = 0
				last_dir = dir
		else:
			# continuing same direction
			if dir != 0:
				trend_count += 1
				new_dir_count = 0

				if trend_count >= trend_label_steps:
					place_label = true
					trend_count = 0

			last_dir = dir

		# ---------------------------------------
		# Actually add the label
		# ---------------------------------------
		if place_label:
			var lbl := Label.new()
			lbl.text = "$" + str(curr)
			lbl.add_theme_font_size_override("font_size", 55)

			lbl.add_theme_color_override(
				"font_color",
				Color(1,0,0) if curr < prev else Color(0,1,0)
			)

			lbl.position = Vector2(out[i].x - 115, max(out[i].y - 95, 0))
			add_child(lbl)
