extends Node2D
@export var employee_list: Array[Resource] = []
@export var Cafe: Resource
@export var employee_ = preload("res://Scenes/employee_display.tscn")
const employee_path = "res://Resources/Employee.tres" 

func _ready() -> void:
	fill_employees(0)
	pass
		
func fill_employees(cafe_pos):
	Cafe = Tools.PlayerData.owned_cafes[cafe_pos]
	$CafeName.text = Cafe.shop_name

	for emp_resource in Cafe.employee_list:
		employee_list.append(emp_resource)

		var emp_ui = employee_.instantiate()
		emp_ui.setup(emp_resource) # THIS is the reference
		emp_ui.cafe = Cafe
		$Employee_List.add_child(emp_ui)

	print($Employee_List.get_children())
