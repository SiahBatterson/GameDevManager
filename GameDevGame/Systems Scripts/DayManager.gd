extends Node

signal day_started
signal day_ended

var _timer: Timer
var _day_length: int
var pause_time: bool = false

func _ready():
	# If Tools is already initialized, manually trigger the setup
	if Tools.Config:
		_on_day_length_ready()
	else:
		Tools.day_length_ready.connect(_on_day_length_ready)

func _on_day_length_ready():
	# Reference Config to set length 
	_day_length = Tools.Config.Day_Length if Tools.Config else 60
	start_day()

func _process(_delta):
	if _timer and is_instance_valid(_timer):
		# The day pauses if the dev_paused (events/popups) 
		# OR the manual pause_time is true [cite: 7, 9]
		var should_be_paused = Tools.dev_paused or Tools.pause_time
		
		if _timer.paused != should_be_paused:
			_timer.paused = should_be_paused

# ==========================================================
# Timer Logic
# ==========================================================

func start_day():
	_clear_timer()
	_timer = Timer.new()
	_timer.process_callback = Timer.TIMER_PROCESS_IDLE
	_timer.wait_time = _day_length
	_timer.one_shot  = true
	_timer.timeout.connect(_on_day_ended)
	add_child(_timer)
	_timer.start()

	day_started.emit()
	print("DayManager: day %d started" % Tools.PlayerData.day)

func _clear_timer():
	if _timer and is_instance_valid(_timer):
		_timer.stop()
		_timer.queue_free()
	_timer = null

func get_day_progress() -> float:
	if not _timer or not is_instance_valid(_timer):
		return 0.0
	return 1.0 - (_timer.time_left / _day_length)

# ==========================================================
# End of Day Sequence
# ==========================================================

# Inside Core.gd (Tools)

func toggle_pause():
	pause_time = !pause_time
	print("Game Paused: %s" % pause_time)

func _on_day_ended():
	# Ensure data persists in PlayerData [cite: 17]
	Tools.PlayerData.day += 1
	print("DayManager: day %d ended" % Tools.PlayerData.day)
	
	# 1. Signal internal systems (like DevTracker) [cite: 1, 2]
	day_ended.emit()
	
	# 2. Handle Logic
	_process_employee_retention()
	
	# 3. Economy Ticks [cite: 13]
	EconomyManager.end_of_day()
	EconomyManager.calculate_studio_success()
	
	# 4. Save and Restart
	SaveManager.save(Tools.PlayerData)
	start_day()

func _process_employee_retention():
	var to_remove = []
	# Use the array from PlayerData [cite: 17]
	for employee in Tools.PlayerData.corperate_employees:
		# Note: Your CorperateEmployee script uses 'quit_caluclator' 
		# rather than 'should_stay' 
		employee.quit_caluclator()
		if employee.is_quit:
			to_remove.append(employee)
			_spawn_quit_popup(employee)
			
	for e in to_remove:
		Tools.PlayerData.corperate_employees.erase(e)

func _spawn_quit_popup(employee):
	var scene = load("res://Employee_Left.tscn")
	if scene:
		var instance = scene.instantiate()
		if instance.has_method("setup"):
			instance.setup(employee)
		get_tree().current_scene.add_child(instance)
