extends Resource
class_name PlayerData

@export var Studio_Name: String = "My Cafe"
@export var money: float = 0.0
@export var day: int
@export var fans: int

@export var lifetime_revenue: int

@export var cash_history: Array[float] = []
@export var sales_history: Array[int] = []
@export var profit_history: Array[float] = []

@export var games_on_sale: Array[Project] = []

# Upgrades
@export var TalentManager: Resource

@export var studio_success: int #1-10

# Must be typed as Array[Resource] so Godot knows to deserialize correctly

@export var current_project: Project

@export var corperate_employees: Array[Resource] = []

func employee_quality_modifier():
	var quality_mod = 0
	if len(corperate_employees) > 1:
		for employee in corperate_employees:
			var lower = employee.intelligence/2
			var upper = employee.intelligence*1.5
			quality_mod += randf_range(lower,upper)
	if quality_mod > 0 and len(corperate_employees) > 0:
		quality_mod = quality_mod/len(corperate_employees) 
	return quality_mod


func fire_employee(id):
	for employee in corperate_employees:
			if employee.id == id:
				corperate_employees.erase(employee)
				break

func check_used_ids(id):
	var is_used = false
	for employee in corperate_employees:
		if employee.id == id:
			is_used = true
			break
	return is_used

func calculate_studio_cost():
	var salary_amount = 0
	for employee in corperate_employees:
		salary_amount += (employee.cost/365)
	studio_success = EconomyManager.calculate_studio_success()
	return salary_amount

	
	
	
