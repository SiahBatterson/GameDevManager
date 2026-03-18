extends Resource
class_name Office

@export var office_id: int
@export var office_name: String = "Cafe "
@export var lifetime_rev: float = 0.0
@export var lifetime_cost: float = 5.0
@export var base_daily_cost: float = 0.0
@export var base_daily_rev: float = 0.0

# If upgrades are also Resources, type them properly. Otherwise they will break saving.
@export var upgrades: Array[Resource] = []

# Employees MUST be Resources. Never store nodes or script instances here.
@export var employee_list: Array[Employee] = []
