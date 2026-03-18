extends Node2D

func _ready() -> void:
	pass
	#$DayTimer.start_timer()
	
func _input(event: InputEvent) -> void:
	pass#Tools.change_money(100000,"r")

func _process(delta):
	if !Tools.dev_paused:
		if DevelopmentTracker.current_project != null:
			$StageProgressTracker/Label.text = "Stage " + str(DevelopmentTracker.current_project.Stage)
		$StageProgressTracker.visible = true
	else:
		$StageProgressTracker.visible = false
	if !Tools.dev_paused and DevelopmentTracker.current_project:
		$StageProgressTracker.visible = true
	if !Tools.dev_paused and DevelopmentTracker.current_project == null:
		$StageProgressTracker.visible = false
	$MoneyLabel.text = str(Tools.PlayerData.money)
