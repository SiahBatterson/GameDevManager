extends Control
var star_prefab = preload("res://Scenes/star_for_rating.tscn")
var project: Project

func setup_project_information():
	await get_tree().create_timer(0.5).timeout

	project = Tools.PlayerData.current_project
	if project != null:
		budget_over()
		$Budget.text = str(int(project.project_budget))
		$Name.text = project.project_name
		$Genre.text = "Genre: "+ project.project_genre
		var percent_spent = clamp((DevelopmentTracker.amount_spent_on_project / project.project_budget) * 100.0, 0.0, 100.0)
		#print("Spent: " + str(DevelopmentTracker.amount_spent_on_project))
		#print("Allocated: " + str(project.project_budget))
		var stage_progress: int
		for i in project.Stage - 1:
			stage_progress+= 20
		stage_progress += project.Stage_Progress
		$StageProgress.value = stage_progress
		$Spent.value = percent_spent
		for i in range(project.Quality):
			$RatingContainer.add_child(star_prefab.instantiate())

func _ready():
	Tools.connect("day_start",Callable(self,"setup_project_information"))
	project = Tools.PlayerData.current_project
	if project != null:
		$Budget.text = "Project Budget: " + str(int(project.project_budget))
		$Name.text = project.project_name
		$Genre.text = "Genre: "+ project.project_genre
		var percent_spent = clamp((DevelopmentTracker.amount_spent_on_project / project.project_budget) * 100.0, 0.0, 100.0)
		print("Spent: " + str(DevelopmentTracker.amount_spent_on_project))
		print("Allocated: " + str(project.project_budget))
		var stage_progress: int
		for i in project.Stage - 1:
			stage_progress+= 20
		stage_progress += project.Stage_Progress
		$StageProgress.value = stage_progress
		$Spent.value = percent_spent
		for i in range(project.Quality):
			$RatingContainer.add_child(star_prefab.instantiate())

func _process(delta):
	if DevelopmentTracker.current_project != null:
		$Gameplay/Value.text = str(DevelopmentTracker.current_project.gameplay)
		$Art/Value.text = str(DevelopmentTracker.current_project.art)
		$Music/Value.text = str(DevelopmentTracker.current_project.music)

func budget_over():
	if project.project_budget < project.total_spent:
		$Spent/Extra.visible = true
		var percent_over = project.total_spent/project.project_budget
		$Spent/Extra.text = "+" + str(int(percent_over)) + "%"
	else:
		$Spent/Extra.visible = false
