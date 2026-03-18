extends Control
@export var Employee: Resource
@export var Shop: Resource
var star_prefab = preload("res://Scenes/star_for_rating.tscn")
var hovered: bool = false
@export var is_purchase = true
var card_tooltip

func _ready() -> void:
	if !is_purchase:
		$Buy.visible = false

func setup_card(cafe: Resource):
	Shop = cafe
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
#	Employee.c
	if Employee.rating < 1:
		Employee.rating = 1
	if Employee.rating == null:
		await get_tree().process_frame
		print("Failed to fetch card")
		setup_card(cafe)
	var temp_int: int = Employee.rating
	if temp_int == null:
		temp_int = 1
	if Employee.rating < 1:
		Employee.rating = 1
	for i in range(temp_int):
		$RatingContainer.add_child(star_prefab.instantiate())
	$Name_Label.text = Employee.name
	$Cost.text = str(Employee.cost)
	print("Card setup")
	
func on_buy_hover():
	if !hovered:
		var button = $Buy
		var tween = get_tree().create_tween()
		tween.tween_property(button, "scale", Vector2(1.1,1.1),0.1)
		print("Rating: " + str(Employee.rating))
		hovered = true
	#tween.tween_callback($Sprite.queue_free)
	
func on_buy_unhover():
	if hovered:
		var button = $Buy
		var tween = get_tree().create_tween()
		tween.tween_property(button, "scale", Vector2(1,1),0.1)
		hovered = false

func on_hover():
	var salary_tooltip = "Salary: " + str(Employee.cost)
	var intelligence_tooltip = "Intelligence: " + str(Employee.intelligence)
	var commitment_tooltip = "Commitment: " + str(Employee.commitment)
	var speed_tooltip = "Speed: " + str(Employee.speed)
	var tooltip = load("res://ProjectEvents/tooltip.tscn")
	card_tooltip = tooltip.instantiate()
	card_tooltip = card_tooltip.duplicate()
	card_tooltip.create([Employee.name,salary_tooltip, intelligence_tooltip,commitment_tooltip,speed_tooltip])
	get_tree().current_scene.add_child(card_tooltip)

func exit_hover():
	card_tooltip.queue_free()


func _on_buy_pressed() -> void:
	Tools.PlayerData.corperate_employees.append(Employee)
	Tools.save_player_data()
	print("BOUGHT EMPLOYEE")
