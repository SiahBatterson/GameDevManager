extends Node2D
@export var employee_list = 3
@export var Cafe: Resource
@export var employee_card = preload("res://Scenes/employee_card.tscn")
const employee_path = "res://Resources/Employee.tres" 

func _ready() -> void:
	Cafe = Tools.PlayerData.owned_cafes[0]
	for i in Tools.PlayerData.owned_cafes:
		print("Employees: " + str (i.employee_list))
		pass
	for i in range(employee_list):
		var employee_preset = ResourceLoader.load(employee_path)
		var new_employee = employee_preset.duplicate()
		new_employee.create_employee()
		var new_card = employee_card.instantiate()
		new_card.Employee = new_employee
		print("--=-=-=-=-=-=-=-=-=-=-=-")
		print("Speed: " + str(new_employee.speed))
		print("Commitment: " + str(new_employee.commitment))
		print("Rating: " + str(new_employee.rating))
		print("Cost: " + str(new_employee.cost))
		print("--=-=-=-=-=-=-=-=-=-=-=-")
		$CardContainer.add_child(new_card)
		new_card.setup_card(Cafe)
		
func reset():
	get_tree().reload_current_scene()
