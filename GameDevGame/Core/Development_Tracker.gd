extends Node

# ==========================================================
# Development_Tracker — active project development
#
# Reads/writes Tools.PlayerData.current_project (RunData).
# Listens to DayManager.day_ended for daily ticks.
# ==========================================================

var current_project: Project
var amount_spent_on_project: float

signal show_stage_progress
signal hide_stage_progress

const EVENT_CHANCE         := 0.04
const DAYS_FOR_PROJECT_AVG := 90

var used_events: Array = []

@export var events: Array = [
	preload("res://ProjectEvents/ArtGameplay.tres"),
	preload("res://ProjectEvents/FireQuestionableStaff.tres"),
	preload("res://ProjectEvents/Invest1k.tres"),
	preload("res://ProjectEvents/RandomInvest.tres")
]


# ==========================================================
# Ready
# ==========================================================

func _ready():
	DayManager.day_ended.connect(prog_tick)
	current_project = Tools.PlayerData.current_project
	# If a completed project was left in save, clear it
	if current_project != null and current_project.Stage > 4:
		current_project = null
		Tools.dev_paused = true


# ==========================================================
# Start New Project
# ==========================================================

func start_development(proj_name: String, budget: float, genre):
	var speed_mod = _employee_stat_mod("speed")
	var int_mod   = _employee_stat_mod("intelligence")
	print("SpeedMod: %.2f | IntMod: %.2f" % [speed_mod, int_mod])

	var p: Project = load("res://Resources/Core Resources/Project.tres").duplicate()
	p.project_name  = proj_name
	p.project_genre = genre
	p.project_budget = int(budget * 1.4)
	p.daily_cost     = int(budget / DAYS_FOR_PROJECT_AVG)
	p.project_speed  = calculate_speed(budget) * speed_mod
	p.chance_to_quality_up *= int_mod
	p.Stage = 1
	_apply_budget_bonus(p, budget)

	current_project = p
	Tools.PlayerData.current_project = p
	amount_spent_on_project   = 0.0
	show_stage_progress.emit()
	print("Project started: %s" % p.project_name)


func _employee_stat_mod(stat: String) -> float:
	if Tools.PlayerData.corperate_employees:
		pass
	else:
		return 1
	var employees = Tools.PlayerData.corperate_employees
	if employees.is_empty():
		return 1.0
	var total = 0.0
	for e in employees:
		total += e.get(stat)
	var avg = clamp(total / employees.size(), 1.0, 10.0)
	return 1.0 + pow(avg / 10.0, 2.0) * 3.0


func _apply_budget_bonus(p: Project, budget: float):
	if budget > 900_000:
		p.Quality              += randf_range(1.0, 2.0)
		p.quality_modifier     += randf_range(0.5, 1.8)
		p.quality_addative     += 0.1
		p.chance_to_quality_up += 0.08
	elif budget > 95_000:
		p.Quality              += randf_range(0.0, 2.0)
		p.quality_modifier     += randf_range(0.1, 0.9)
		p.chance_to_quality_up += 0.03
	elif budget > 9_000:
		p.quality_modifier     += randf_range(0.0, 0.3)


# ==========================================================
# Speed Calculation
# ==========================================================

func calculate_speed(budget: float) -> float:
	const TIERS = [1_000.0, 10_000.0, 100_000.0, 1_000_000.0, 10_000_000.0]
	var min_mult = 0.8 * randf_range(0.9, 1.1)
	var max_mult = 1.2 * randf_range(0.9, 1.1)
	budget = clamp(budget, TIERS[0], TIERS[-1])

	var tier = 0
	for i in range(TIERS.size()):
		if budget >= TIERS[i]: tier = i

	var bias   = float(tier) / float(TIERS.size() - 1)
	var roll   = randf()
	var biased = lerp(pow(roll, 2.0), sqrt(roll), bias)
	return lerp(min_mult, max_mult, biased)


# ==========================================================
# Stage Progression
# ==========================================================

func progress_stage():
	Tools.dev_paused = true
	hide_stage_progress.emit()
	current_project.score_update()
	print("Stage %d complete | Score: %.2f" % [current_project.Stage, current_project.Score])

	if current_project.Stage <= 4:
		current_project.Stage          += 1
		current_project.Stage_Progress  = 0
		current_project.quality_modifier *= randf_range(0.95, 1.05)

		var popup = load("res://Resources/stage_popup.tscn").instantiate()
		popup.project = current_project
		get_tree().current_scene.add_child(popup)
		popup.setup_stage()
	else:
		# Project complete — hand off to release flow
		_on_project_complete()


func _on_project_complete():
	Tools.meta.total_games_shipped += 1
	Tools.PlayerData.games_on_sale.append(current_project)
	current_project = null
	Tools.PlayerData.current_project = null
	Tools.dev_paused = false
	print("Project shipped! Total shipped: %d" % Tools.meta.total_games_shipped)


# ==========================================================
# Events
# ==========================================================

func summon_event():
	Tools.dev_paused = true
	var popup = load("res://Scenes/Project_Event.tscn").instantiate()
	popup.projectEvent = _choose_event()
	get_tree().current_scene.add_child(popup)


func _choose_event():
	if events.is_empty(): return null
	var available = events.filter(func(e): return e.id not in used_events)
	if available.is_empty():
		used_events.clear()
		available = events.duplicate()
	var chosen = available[randi_range(0, available.size() - 1)]
	used_events.append(chosen.id)
	return chosen


# ==========================================================
# Daily Tick  (connected to DayManager.day_ended)
# ==========================================================

func prog_tick():
	if current_project == null or Tools.dev_paused or Tools.pause_time:
		print("Paused")
		return

	Tools.change_money(-current_project.daily_cost, "dev_daily_cost")
	amount_spent_on_project       += current_project.daily_cost
	current_project.total_spent    = amount_spent_on_project
	Tools.PlayerData.current_project      = current_project

	var roll = randi_range(0, 50) * Tools.Config.player_intellgience
	if roll > 25:
		_tick_progress(roll)
	elif current_project.Stage_Progress < 0:
		current_project.quality_modifier *= randf_range(0.99, 1.02)


func _tick_progress(roll: int):
	if roll > 47:
		match randi_range(1, 3):
			1: current_project.art      += 1
			2: current_project.gameplay += 1
			3: current_project.music    += 1

	if randf_range(0, 2) < EVENT_CHANCE and current_project.Stage_Progress < 15:
		summon_event()

	_try_quality_up()

	current_project.Stage_Progress += 1 + Tools.Config.debug_dev_speed

	var notif = load("res://Resources/notification_sprite.tscn").instantiate()
	add_child(notif)

	if current_project.Stage_Progress > 19:
		progress_stage()


func _try_quality_up():
	if current_project.chance_to_quality_up <= 1.0:
		return
	var roll      = randf_range(-4.0, 1.0 + current_project.chance_to_quality_up)
	var benchmark = 1.0 + current_project.Stage / 10.0
	if roll > benchmark:
		current_project.quality_modifier += randf_range(0.0, 0.05) * current_project.quality_addative
		print("Quality Up!")
