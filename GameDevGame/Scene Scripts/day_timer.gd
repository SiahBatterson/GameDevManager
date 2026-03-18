extends Sprite2D

# ==========================================================
# DayProgressBar — purely visual, reads from DayManager
# Does not drive any game logic
# ==========================================================

func _ready():
	#value = 0
	DayManager.day_started.connect(_on_day_started)


func _process(_delta):
	if Tools.pause_time:
		return
	#value = DayManager.get_day_progress() * max_value
	$Label.text = str(Tools.PlayerData.day)


func _on_day_started():
	pass#value = 0
