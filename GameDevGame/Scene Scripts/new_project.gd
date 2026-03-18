extends Control

var project_name: String = ""
var budget: float = 0.0
var office: Office = null
var genre: String = ""

@onready var office_option: OptionButton = $Office/TextEdit
@onready var name_input: TextEdit = $Name/TextEdit
@onready var budget_input: OptionButton = $Budget/TextEdit
@onready var genre_input: TextEdit = $Genre/TextEdit

var price


func _ready() -> void:
	Tools.pause_time = true


func _process(delta: float) -> void:
	project_name = name_input.text
	genre = genre_input.text

	match budget_input.text:
		"Low":
			budget = 1000 * randf_range(0.9, 1.2)
		"Medium":
			budget = 10000 * randf_range(0.8, 1.4)
		"High":
			budget = 1000000 * randf_range(0.8, 1.5)
		"Extreme":
			budget = 10000000 * randf_range(0.7, 1.9)
		_:
			budget = 0.0


func _on_button_pressed() -> void:
	print("Check")
	if office == null:
		push_error("No office selected")
		pass
		

	if budget < Tools.PlayerData.money:
		print("Project")
		budget = budget * 1
		
		DevelopmentTracker.start_development(
			project_name,
			budget,
			genre
		)

		price = $Label/HSlider.value

		DevelopmentTracker.current_project.price = price

		print("Project with budget: " + str(budget))
		Tools.dev_paused = false
		var tween = get_tree().create_tween()
		tween.tween_property(self, "position", position + Vector2(300, 0), 0.2)
		tween.tween_callback(queue_free)
		Tools.pause_time = false

	else:
		Tools.not_enough_money()
		print("NOT ENOUGH MONEY")



func punch_scale():
	var tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_OUT)

	tween.tween_property($Label2, "scale", Vector2(.7, .7), 0.08)
	tween.tween_property($Label2, "scale", Vector2(.6,.6), 0.08)

func _on_h_slider_value_changed(value:float) -> void:
	punch_scale()
	$Label2.text = str($Label/HSlider.value) + "$"
