extends Control

@export var padding := 50
@export var bar_spacing := 0.3  # Gaps between clusters of bars
@export var label_font: Font
@export var grid_color := Color(1, 1, 1, 0.1)

func _ready():
	# Connect to the signal in Tools (Core.gd)
	# This ensures the graph updates every time a sale is calculated
	Tools.daily_sales_reported.connect(_on_sales_updated)
	queue_redraw()

func _on_sales_updated(_project: Project, _day: int, _sales: int) -> void:
	queue_redraw()

func _draw():
	# Data Source: Pulling directly from PlayerData as requested 
	var active_games = Tools.PlayerData.games_on_sale
	
	if active_games.is_empty():
		if label_font:
			draw_string(label_font, size / 2, "No Active Sales Data", HORIZONTAL_ALIGNMENT_CENTER)
		return

	# 1. Determine Bounds and Maximums
	var max_days = 0
	var max_revenue = 1.0
	
	for game in active_games:
		# Use the project's internal daily_sales array 
		max_days = max(max_days, game.daily_sales.size())
		for sale_count in game.daily_sales:
			var revenue = sale_count * game.price 
			max_revenue = max(max_revenue, revenue)

	# Safety check for empty arrays
	if max_days == 0: return

	# 2. Setup Drawing Dimensions
	var chart_w = size.x - (padding * 2)
	var chart_h = size.y - (padding * 2)
	var day_width = chart_w / max_days
	var colors = [Color.MEDIUM_AQUAMARINE, Color.CORNFLOWER_BLUE, Color.INDIAN_RED, Color.GOLD]

	# 3. Draw Background Grid & Y-Axis Labels
	var num_grid_lines = 5
	for i in range(num_grid_lines + 1):
		var y_ratio = i / float(num_grid_lines)
		var y_pos = size.y - padding - (y_ratio * chart_h)
		
		draw_line(Vector2(padding, y_pos), Vector2(size.x - padding, y_pos), grid_color)
		
		if label_font:
			var label_val = snapped(y_ratio * max_revenue, 1)
			draw_string(label_font, Vector2(5, y_pos + 4), str(label_val), HORIZONTAL_ALIGNMENT_LEFT, -1, 12)

	# 4. Draw Bars
	# We iterate through days first, then projects, to cluster them
	for day_idx in range(max_days):
		# Calculate horizontal space for this day's cluster
		var x_start = padding + (day_idx * day_width)
		var cluster_width = day_width * (1.0 - bar_spacing)
		var individual_bar_w = cluster_width / active_games.size()
		
		for p_idx in range(active_games.size()):
			var game = active_games[p_idx]
			
			# Check if the game has data for this specific day
			if day_idx < game.daily_sales.size():
				var sales = game.daily_sales[day_idx]
				var revenue = sales * game.price
				var bar_height = (revenue / max_revenue) * chart_h
				
				if bar_height > 0:
					var bar_x = x_start + (p_idx * individual_bar_w)
					var bar_y = size.y - padding - bar_height
					var bar_rect = Rect2(Vector2(bar_x, bar_y), Vector2(individual_bar_w - 2, bar_height))
					
					var color = colors[p_idx % colors.size()]
					draw_rect(bar_rect, color)
					# Add a subtle highlight top edge
					draw_line(Vector2(bar_x, bar_y), Vector2(bar_x + individual_bar_w - 2, bar_y), color.lightened(0.3), 1)

	# 5. Draw Legend (Top Right)
	if label_font:
		for i in range(active_games.size()):
			var game = active_games[i]
			var color = colors[i % colors.size()]
			var legend_pos = Vector2(size.x - padding - 150, padding + (i * 20))
			
			draw_rect(Rect2(legend_pos, Vector2(12, 12)), color)
			draw_string(label_font, legend_pos + Vector2(20, 11), game.project_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 12)
