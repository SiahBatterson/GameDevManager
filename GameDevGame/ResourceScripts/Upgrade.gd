extends Resource
class_name Upgrade

# This allows you to edit these in the Inspector
@export var upgrade_name: String = "My Cafe"
@export var cost: int = 0
@export var is_on_timer: bool = false
@export var timer_interval: int = 1
@export var cost_to_use_bool: bool = false
@export var cost_to_use: int = 1
var intial_cost
@export var effect_key: String = ""
@export var effect_value: float = 0.0
@export var requires_total_upgrades: int = 0
@export var requires_upgrade: String = ""   # some other upgrade name
@export var requires_upgrade_count: int = 0
@export var variable_pricing: bool = false
var has_setup: bool = false
var intial_cost_to_use = 0
@export var variable_pricing_mult: float = 0.5
@export var variable_effect: float = 1.0
@export var variable_cost_to_use: float = 1.0

func setup() -> void:
	intial_cost = cost
	intial_cost_to_use = cost_to_use
	print(str(intial_cost))
	has_setup = true

func check() -> void:
	if variable_pricing and has_setup:
		print("checking pricing")
		cost = intial_cost*(Tools.get_all_upgrades_of_name(upgrade_name)*variable_pricing_mult)

# DO NOT MUTATE cost here. Only calculate and return.
func get_variable_cost(owned_count: int) -> float:
	if not variable_pricing and has_setup:
		return intial_cost
	if has_setup:
		return intial_cost * (1 + (owned_count * variable_pricing_mult))
	return 0.0
	
func get_variable_cost_to_use(owned_count: int) -> float:
	if not variable_pricing and has_setup:
		return intial_cost_to_use
	if has_setup:
		return intial_cost_to_use * ((owned_count * variable_cost_to_use))
	return 0.0
	
