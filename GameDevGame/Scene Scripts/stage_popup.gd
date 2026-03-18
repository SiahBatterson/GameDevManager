extends Control

var current_stage: int = 2
var project: Project
var quality_send: float = 1
var budget_percent_increase: float = 1
var dev_time_add = 0
var price = 1
var social_media = false
var influencers = false
var firm = false
var marketing_cost = 0

func setup_stage():
	Tools.pause_time = true
	current_stage = project.Stage
	$RotatingOption/Budget_Increase.visible = false
	$RotatingOption/Add_Money.visible = false
	$RotatingOption/Time_Increase.visible = false
	$RotatingOption/Add_Dev_Time.visible = false
	project = DevelopmentTracker.current_project
	$Project_Name.text = project.project_name
	$Est_spent.text = str(int(DevelopmentTracker.amount_spent_on_project))
	$RotatingOption/Budget_Increase.get_popup().add_theme_font_size_override("font_size", 50)
	$RotatingOption/Time_Increase.get_popup().add_theme_font_size_override("font_size", 50)
	$RotatingOption/Price.visible = false
	if current_stage == 2:
		$RotatingOption/Budget_Increase.visible = true
		$RotatingOption/Add_Money.visible = true
	if current_stage == 3:
		$RotatingOption/Time_Increase.visible = true
		$RotatingOption/Add_Dev_Time.visible = true
		$RotatingOption/Price.visible = false
	if current_stage == 4:
		$Final.visible = true
		$Final/Stage3.visible = true
		$RotatingOption/Price.visible = false
		$RotatingOption.visible = false
	if current_stage == 5:
		$Finish.text = "Submit Product"
		$Final/Stage4/Rating2.text = str(DevelopmentTracker.current_project.Quality)+"/5"
		$Final.visible = true
		$Final/Stage4.visible = true
		$Final/Stage3.visible = false
		$RotatingOption/Price.visible = false
		$RotatingOption.visible = false
		$DevFocus.visible = false
		$Label.visible = false


func _process(delta: float) -> void:
	if project == null:
		return
	$Final/Stage3/Rating.text = str(project.Quality)+"/5"
	$RotatingOption/Price/Label.text = "Price: " + str($RotatingOption/Price.value) + "$"
	if current_stage == 2:
		var budget_extra_match = $RotatingOption/Budget_Increase.get_selected()
		match budget_extra_match:
			0:
				quality_send = randf_range(1,1.1)
				budget_percent_increase = 1.05
				#5%
			1:
				quality_send = randf_range(1,1.3)
				budget_percent_increase = 1.10
				#10%
			2:
				quality_send = randf_range(1,1.6)
				budget_percent_increase = 1.25
				#25%
			3:
				quality_send = randf_range(1,1.9)
				budget_percent_increase = 1.30
				#30%
			4:
				pass
		#print(quality_send)
	if current_stage == 3:
		var budget_extra_match = $RotatingOption/Time_Increase.get_selected()
		match budget_extra_match:
			0:
				dev_time_add = 5
				#5%
			1:
				dev_time_add = 10
				#10%
			2:
				dev_time_add = 25
				#25%
			3:
				dev_time_add = 30
				#30%
			4:
				dev_time_add = 0
	if current_stage == 4:
		if $"Final/Stage4/Social Media".button_pressed:
			social_media = true
		if $Final/Stage4/Influencers.button_pressed:
			influencers = true
		if $Final/Stage4/Firm.button_pressed:
			firm = true
		pass

func send_stage_info():
	var focus_dev = $DevFocus.get_selected()
	match focus_dev:
		0:
			DevelopmentTracker.current_project.art += (randi_range(1,4))
		1:
			DevelopmentTracker.current_project.gameplay += (randi_range(1,4))
		2:
			DevelopmentTracker.current_project.music += (randi_range(1,4))


	print("Art: " + str(DevelopmentTracker.current_project.art))
	print("Gameplay: " + str(DevelopmentTracker.current_project.art))
	print("Music: " + str(DevelopmentTracker.current_project.art))
	if current_stage == 2:
		DevelopmentTracker.current_project.chance_to_quality_up += quality_send
		#DevelopmentTracker.current_project.project_budget = (DevelopmentTracker.current_project.project_budget*budget_percent_increase)/DevelopmentTracker.current_project.total_ticks
		DevelopmentTracker.current_project.price = $RotatingOption/Price.value
	if current_stage == 3:
		DevelopmentTracker.current_project.Stage_Progress -= dev_time_add
		if dev_time_add == 5:
			DevelopmentTracker.current_project.chance_to_quality_up+= 0.07
			DevelopmentTracker.current_project.quality_addative 	= 1.2
		if dev_time_add == 10:
			DevelopmentTracker.current_project.chance_to_quality_up+= 0.11
			DevelopmentTracker.current_project.quality_addative = 1.4
		if dev_time_add > 10:
			DevelopmentTracker.current_project.chance_to_quality_up+= 0.19
			DevelopmentTracker.current_project.quality_addative = 1.6
	if current_stage == 4:
		print("Stage 4")
		var marketing_temp
		var fans_gained
		fans_gained = Tools.PlayerData.fans
		if social_media:
			marketing_temp += 0.05
			fans_gained += 1
			fans_gained *= randf_range(1,1.05)
			print("MARKETING")
		if influencers:
			marketing_temp += 0.05
			fans_gained += 1
			fans_gained *= randf_range(1,1.05)
			print("MARKETING")
		if firm:
			marketing_temp += 0.15
			fans_gained += 3
			fans_gained *= randf_range(1.05,1.35)
			print("MARKETING")
		Tools.PlayerData.fans += fans_gained
		marketing_cost = marketing_temp

func _on_finish_pressed() -> void:
	send_stage_info()
	Tools.dev_paused = false
	for i in get_children():
		if i is Control:
			i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if project.Stage == 5:
		print("Game Finish")
		finish_game()
		Tools.PlayerData.games_on_sale = EconomyManager.games_on_sale
	#print(project.Stage)
	Tools.pause_time = false

	var tween = get_tree().create_tween()
	tween.tween_property(self, "position", position + Vector2(300, 0), 0.2)
	tween.tween_callback(queue_free)


func redesign():
	project.Stage = 1
	project.Stage_Progress = 0
	Tools.dev_paused = false
	for i in get_children():
		if i is Control:
			i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween = get_tree().create_tween()
	tween.tween_property(self, "position", position + Vector2(300, 0), 0.2)
	tween.tween_callback(queue_free)

func finish_game():
	DevelopmentTracker.projects.append(project)
	EconomyManager.games_on_sale.append(project)
	#Tools.SalesGraph_Proc.register_project(project)
	DevelopmentTracker.current_project = null
