# ShopData.gd
extends Resource
# This allows you to edit these in the Inspector

class_name Employee

@export var speed: int
@export var cost: float
@export var commitment: int
@export var intelligence: int

@export var name: String
@export var daily_cost: float
@export var rating: int

@export var id: int
	
func create_employee():
	var name_int = randi_range(0,4)
	match name_int:
		0:
			name = "John"
		1:
			name = "Greg"
		2:
			name = "Jeff"
		3:
			name = "Cailyn"
		4:
			name = "Stephanie"
			
	speed = randi_range(1,10)
	commitment = randi_range(1,10)
	intelligence = randf_range(1,5)
	if speed > 8:
		var should_reduce = randi_range(0,6)
		if should_reduce > 2:
			pass
		var rand_chance = randi_range(0,2)
		speed -= rand_chance
	if commitment > 8:
		var should_reduce = randi_range(0,6)
		if should_reduce > 2:
			pass
		var rand_chance = randi_range(0,2)
		commitment -= rand_chance
	if speed < 3:
		var should_reduce = randi_range(0,7)
		if should_reduce > 2:
			pass
		var rand_chance = randi_range(0,2)
		speed += rand_chance
	if commitment < 3:
		var should_reduce = randi_range(0,7)
		if should_reduce > 2:
			pass
		var rand_chance = randi_range(0,2)
		commitment += rand_chance
	cost = ((speed + commitment) * randf_range(0.8,1.2)) * 5000
	print("Cost: " + str(cost))
	print("Employee Intel: " + str(intelligence))
	daily_cost = cost/365
	var skill_score: float = (float(speed) + float(commitment)) / 20.0
	var cost_score: float = min(1.0, 200.0 / float(cost))
	rating = 5.0 * ((0.7 * skill_score) + (0.5 * cost_score))
	if rating < 1:
		rating = 1
	cost = int(cost)
	rating = int(rating)
	create_id()
	print("Employee Created: " + str(id))


func create_id():
	var temp_id = randi_range(1,100000)
	if Tools.PlayerData.check_used_ids(temp_id):
		create_id()
	else:
		id = temp_id


func should_stay(studio_success: float) -> bool:
	# Normalize both to 0–1
	if studio_success >= 5:
		return false
	var success_factor := studio_success / 10.0
	var commitment_factor := float(commitment) / 10.0

	# Base loyalty score
	var loyalty_score := (commitment_factor * 0.7) + (success_factor * 0.3)

	# Add small randomness so it's not predictable
	var random_variance := randf_range(-0.15, 0.15)
	loyalty_score += random_variance

	# Clamp to safe range
	loyalty_score = clamp(loyalty_score, 0.0, 1.0)

	# Quit if loyalty is too low
	return loyalty_score >= 0.2
	
	
	
