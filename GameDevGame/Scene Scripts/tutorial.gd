extends Control

@onready var text_label: Label = $Text

@export var text_speed := 90.0 # characters per second

var tutorial_text = ["Hello and welcome to [game]", 
"To begin on your game dev journey, first create a game!", 
"here is the panel you can use to create a game concept!",
""]

var current_index = 0
var max_index

signal scroll_text(text)

var full_text := ""
var char_index := 0
var is_scrolling := false

func start_game():
	Tools.PlayerData.Studio_Name = $"Studio Information/Name/TextEdit".text
	var budget_bracket = $"Studio Information/Budget/OptionButton".text
	if budget_bracket == "Low":
		Tools.PlayerData.money = 10000
	if budget_bracket == "Medium":
		Tools.PlayerData.money = 100000
	if budget_bracket == "High":
		Tools.PlayerData.money = 1000000
	Tools.save_player_data()
	scroll_text.connect(text_)
	scroll_text.emit(tutorial_text[current_index])
	max_index = tutorial_text.size()
	$Button.visible = true

func advance_text():
	if current_index < max_index-1:
		current_index += 1
		if current_index == 2:
			var new_project_ = load("res://new_project.tscn").duplicate()
			var new_project = new_project_.instantiate()
			new_project.position.x += 1200
			self.add_child(new_project)
			var tween = get_tree().create_tween()
			var get_pos = Vector2(new_project.position.x,new_project.position.y)
			var new_poso = get_pos
			new_poso.x -= 1200
			tween.tween_property(new_project, "position", new_poso, 0.5)
		scroll_text.emit(tutorial_text[current_index])
	else:
		SceneTransition.change_scene("res://Scenes/main.tscn")

func test():
	print("test")

func text_(text):
	print("yext")
	start_text(text)

func start_text(text: String):
	full_text = text
	char_index = 0
	text_label.text = full_text
	text_label.visible_characters = 0
	is_scrolling = true


func _process(delta):
	if not is_scrolling:
		return

	char_index += text_speed * delta
	text_label.visible_characters = int(char_index)

	if text_label.visible_characters >= full_text.length():
		text_label.visible_characters = -1
		is_scrolling = false


func _input(event):
	if event.is_action_pressed("ui_accept"):
		if is_scrolling:
			# Skip animation, show full text
			text_label.visible_characters = -1
			is_scrolling = false
		else:
			# Placeholder for advancing dialogue / next line
			print("Advance text")


func _on_button_pressed() -> void:
	start_game()
	var tween = get_tree().create_tween()
	var get_pos = Vector2($"Studio Information".position.x,$"Studio Information".position.y)
	var new_poso = get_pos
	new_poso.x += 1200
	tween.tween_property($"Studio Information", "position", new_poso, 0.5)
	tween.tween_callback($"Studio Information".queue_free)
