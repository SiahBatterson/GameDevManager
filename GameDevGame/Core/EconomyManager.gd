extends Node

# ==========================================================
# EconomyManager — sales processing, history, studio score
#
# All persistent history lives in Tools.PlayerData (RunData).
# Local vars are working copies for the current day only.
# ==========================================================

const HISTORY_DAYS := 90

var amount_spent_today = 0.0
var amount_made_today  = 0.0
var daily_sales        = 0


# ==========================================================
# Ready / Init
# ==========================================================

func _ready():
	Tools.money_changed.connect(_track_balance)


func init_economy():
	print("EconomyManager: initialised, %d games on sale" % Tools.PlayerData.games_on_sale.size())


# ==========================================================
# End of Day
# ==========================================================

func end_of_day():
	var salary = Tools.PlayerData.calculate_studio_cost()
	print("Daily cost: %.2f" % salary)
	Tools.change_money(-salary, "salaries")

	_append_history(Tools.PlayerData.cash_history, Tools.PlayerData.money)
	_sales_check()

	amount_made_today  = 0.0
	amount_spent_today = 0.0


# ==========================================================
# Sales
# ==========================================================

# Inside EconomyManager.gd

func _sales_check():
	var total_profit = 0.0
	var total_sales = 0

	# Calculate sales for every active project
	for game in Tools.PlayerData.games_on_sale:
		var s = game.check_sales() # This internally emits Tools.daily_sales_reported 
		total_sales += s
		total_profit += s * game.price

	if total_profit > 0:
		Tools.change_money(total_profit, "sales")

	_remove_dead_games()

	# Store global history in PlayerData 
	_append_history(Tools.PlayerData.sales_history, total_sales)
	_append_history(Tools.PlayerData.profit_history, total_profit)
	_append_history(Tools.PlayerData.cash_history, Tools.PlayerData.money)

	Tools.PlayerData.lifetime_revenue += total_profit


func _remove_dead_games():
	for i in range(Tools.PlayerData.games_on_sale.size() - 1, -1, -1):
		var game = Tools.PlayerData.games_on_sale[i]
		if game.daily_sales.size() < 10:
			continue
		var recent_sum = 0
		for v in game.daily_sales.slice(-10):
			recent_sum += v
		if recent_sum <= 0:
			print("Removing '%s' from stores" % game.project_name)
			Tools.PlayerData.games_on_sale.remove_at(i)


func _fan_growth():
	var lower = daily_sales * 0.01
	var roll  = randf_range(lower, 8.0)
	if   roll < 2: Tools.PlayerData.fans *= 0.95
	elif roll < 3: Tools.PlayerData.fans += 1
	elif roll < 4: Tools.PlayerData.fans += 2
	elif roll < 5:
		Tools.PlayerData.fans += 3
		Tools.PlayerData.fans *= 1.01
	else:
		Tools.PlayerData.fans += 4
		Tools.PlayerData.fans *= 1.02


# ==========================================================
# Studio Success Score
# ==========================================================

func calculate_studio_success() -> float:
	var score = _compute_success_score()
	Tools.PlayerData.studio_success = score
	#if score > Tools.meta.highest_score:
	#	Tools.meta.highest_score = score
	return score


func _compute_success_score() -> float:
	var mid = 15
	var s = _trend(Tools.PlayerData.sales_history,  mid) * 0.50
	var p = _trend(Tools.PlayerData.profit_history, mid) * 0.35
	var c = _trend(Tools.PlayerData.cash_history,   mid) * 0.09
	return clamp(5.0 + (s + p + c) * 4.0, 1.0, 10.0)


# ==========================================================
# Helpers
# ==========================================================

func _append_history(arr: Array, value) -> void:
	arr.append(value)
	if arr.size() > HISTORY_DAYS:
		arr.pop_front()


func _trend(arr: Array, mid: int) -> float:
	var old  = _avg(arr.slice(0, mid))
	var new_ = _avg(arr.slice(mid))
	return clamp((new_ - old) / max(abs(old), 1.0), -1.0, 1.0)


func _avg(arr: Array) -> float:
	if arr.is_empty(): return 0.0
	var total = 0.0
	for v in arr: total += v
	return total / arr.size()


func _track_balance(_new_total: float):
	pass  # Hook here if you need per-day spent/earned breakdown
