extends Control

@export var projectEvent: Resource
@onready var choice1 = $"Choices/Choice 1"
@onready var choice2 = $"Choices/Choice 2"
@onready var event_details = $Event_Details

var correct_choice

func _ready():
	Tools.pause_time = true
	if projectEvent == null:
		print("No project - retrying event creation")
		await get_tree().create_timer(1.0).timeout
		_ready()
	choice1.choice_made.connect(choice_chosen)
	choice2.choice_made.connect(choice_chosen)
	choice1.text = projectEvent.choice1
	choice2.text = projectEvent.choice2
	event_details.text = projectEvent.event_desc
	correct_choice = projectEvent.correct_choice
	print("correct choice: " + str(correct_choice))
	$Label.text = projectEvent.Event_title
	projectEvent.random()

func choice_chosen(choice:String):
	if choice == correct_choice:
		print("Correct!")
		DevelopmentTracker.current_project.Quality += projectEvent.quality_reward
		DevelopmentTracker.current_project.chance_to_quality_up += projectEvent.quality_chance_reward
		DevelopmentTracker.current_project.gameplay += projectEvent.gameplay_reward
		DevelopmentTracker.current_project.art+= projectEvent.art_reward
		DevelopmentTracker.current_project.music += projectEvent.music_reward
		if projectEvent.cost > 1:
			Tools.PlayerData.money -= projectEvent.cost
	else:
		DevelopmentTracker.current_project.Quality -= projectEvent.quality_pen
		DevelopmentTracker.current_project.chance_to_quality_up += projectEvent.quality_chance_pen
		DevelopmentTracker.current_project.gameplay -= projectEvent.gameplay_pen
		DevelopmentTracker.current_project.art -= projectEvent.art_pen
		DevelopmentTracker.current_project.music -= projectEvent.music_pen
	Tools.dev_paused = false
	Tools.pause_time = false
	Tools.tween_to_right(self,900,1)
