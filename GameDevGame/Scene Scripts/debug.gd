extends Control


func call_create_cafe():
	Tools.create_office()
	Tools.save_player_data()

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("debug"):
		Tools.show_debug.emit()


func _ready():
	Tools.show_debug.connect(Callable(self,"show_debug"))

func show_debug():
	self.visible = !self.visible


func debug_project():
	var test_employee = load("res://ResourceScripts/CorperateEmployees/Employee.tres").duplicate()
	test_employee.create_employee()
	Tools.PlayerData.corperate_employees.append(test_employee)
	print(Tools.PlayerData.corperate_employees)
	print(Tools.PlayerData.employee_quality_modifier())

func new_project():
	print("Creating Fresh Project")
	var new_project_ = load("res://Scenes/New_Project.tscn").duplicate()
	var new_project = new_project_.instantiate()
	new_project.position.x += 1200
	get_tree().current_scene.add_child(new_project)
	var tween = get_tree().create_tween()
	var get_pos = Vector2(new_project.position.x,new_project.position.y)
	var new_poso = get_pos
	new_poso.x -= 1200
	tween.tween_property(new_project, "position", new_poso, 0.5)
	print("Finished Creating Fresh Project")

func print_list():
	print("Budget: " + str(DevelopmentTracker.current_project.project_budget))
	print("Quality: " + str(DevelopmentTracker.current_project.quality_modifier))
	print(str(Tools.PlayerData.fans))


func unpause_pressed() -> void:
	DayManager.toggle_pause()


func _on_employee_generation_s_pressed() -> void:
	var test_employee = load("res://ResourceScripts/CorperateEmployees/Employee.tres").duplicate()
	test_employee.create_employee()
	test_employee.commitment = 5
	Tools.PlayerData.corperate_employees.append(test_employee)
	print(Tools.PlayerData.corperate_employees)
	print(Tools.PlayerData.employee_quality_modifier())
