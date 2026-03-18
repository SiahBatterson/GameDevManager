extends Resource

class_name Project

### Inputs ###
@export var project_speed: float = 0.99# 0.8-1.2 base
@export var project_budget: float = 1000
@export var project_name: String = "Project"
@export var project_genre: String
@export var daily_cost: float # 4 stages = 400 ticks = projectbudget/400
@export var price: int
@export var Sale_Strength: int
### Inputs ###

### Object Inputs ###
@export var employees: Array[Employee] = []
@export var location: Office
### Object Inputs ###

### Output ###
@export var Quality: float # 1-5
@export var Sales: int
@export var Cost: float
@export var Score: float
@export var days_on_sale: int = 1
@export var daily_sales: Array[int] = []
### Output ###

### Stage 2 Variables ###
@export var art: int = 0 #1-4
@export var gameplay: int = 0  #1-4
@export var music: int = 0 #1-4
### Stage 2 Variables ###

### Track ###
@export var Stage: int = 1 # 1-4
@export var Stage_Progress: int # 1-20
@export var total_ticks: int = 80
@export var project_information: PackedScene
@export var total_spent: int
### Track###

### Development Variables ###
@export var quality_modifier: float = 1
@export var quality_addative = 1.0
@export var chance_to_quality_up: float = 1.0
### Development Variables ###

func get_employee_modifier() -> float:
	if employees.is_empty():
		return 1 # penalty for no staff

	var total_int = 0

	for e in employees:
		total_int += e.intelligence

	var count := employees.size()

	var int_avg := float(total_int) / count

	# normalize to 0–1
	var int_score := int_avg / 10.0

	# weighted result
	var modifier := int_avg

	return clamp(modifier, 0.6, 1.4)

func project_information_scene():
	pass


func score_update():
	if Stage == 1:
		Score += 5*(quality_modifier)
		stage_progress_stats()
	if Stage == 2:
		Score += 14*(quality_modifier)
		stage_progress_stats()
	if Stage == 3:
		Score += 16*(quality_modifier)
		stage_progress_stats()
	if Stage == 4:
		Score += 22*(quality_modifier)
		stage_progress_stats()
		print("Prior To AGM: " + str(Score))
		var scores = [art, gameplay, music]

		var mean := (art + gameplay + music) / 3.0
		mean = mean/1.5

		# variance
		var variance := 0.0
		for s in scores:
			variance += pow(s - mean, 2)
		variance /= scores.size()

		# tuning value: higher = harsher penalty for imbalance
		var BALANCE_WEIGHT := 0.1

		Score += (mean - variance) * (BALANCE_WEIGHT)
		print("Post To AGM: " + str(Score))
		Sale_Strength = price/(25+(randi_range(-10,10)))
		Sale_Strength = Sale_Strength-randi_range(-1,1)
		print("SS: " + str(Sale_Strength))
	Quality = int(Score/35)
	if Quality > 5:
		Quality = 5
	if Quality < 1:
		Quality = 1

func check_sales() -> int:
	var sales := 0.0
	var starting_num := 1.0

	var num = randi_range(1, 3)
	var check_price = randf_range(0,price)
	if Tools.PlayerData.fans > 0:
		if check_price < 3:
			num += randi_range((Tools.PlayerData.fans / 4), (Tools.PlayerData.fans / 2.5))
		else:
			num += randi_range((Tools.PlayerData.fans / 8), (Tools.PlayerData.fans / 4))
	else:
		num = num

	var time_debuff = int(days_on_sale * 1.5)
	var price_debuff
	if price >= 5:
		price_debuff = int(price * 6)
	else:
		price_debuff = int(price/2)


	time_debuff -= Quality
	price_debuff -= Quality
	
	var skill_diff = randf_range(0.4, 1.1)
	if price <= 5:
		skill_diff += 0.1

	if days_on_sale < 5:
		starting_num = 2
	elif days_on_sale > 40:
		starting_num = -6
	elif days_on_sale > 20:
		starting_num = -2
	elif days_on_sale > 10:
		starting_num = 1

	starting_num += num
	starting_num *= Quality

	if days_on_sale > 10:
		starting_num /= 1.2
	if days_on_sale > 20:
		starting_num /= 2.0
	if days_on_sale > 40:
		starting_num /= 2.5

	var strength = clamp(5.0 - (time_debuff + price_debuff), 0.0, 5.0)
	var t = strength / 5.0

	var multi = lerp(0.5, 1.1, t)
	multi -= (days_on_sale / 90.0)
	multi *= randf_range(0.80, 1.05)

	var randomsalesbumpchance = randi_range(0,100)
	if randomsalesbumpchance > 90:
		print("Sales Bump!")
		multi += randf_range(0.2,0.7)

	sales = starting_num * multi * skill_diff

	if sales < 1:
		sales = 0

	var final_sales := int(sales)

	# --- Smooth using last 3-day average ---
	if daily_sales.size() >= 3:
		var last3_avg = (
			daily_sales[daily_sales.size() - 1] +
			daily_sales[daily_sales.size() - 2] +
			daily_sales[daily_sales.size() - 3]
		) / 3.0
		
		final_sales = int(lerp(last3_avg, float(final_sales), 0.25))

	elif daily_sales.size() > 0:
		var yesterday = daily_sales[daily_sales.size() - 1]
		final_sales = int(lerp(float(yesterday), float(final_sales), 0.35))

	if days_on_sale < 5 and final_sales < 5:
		final_sales = 5

	daily_sales.append(final_sales)

	days_on_sale += 1
	Tools.daily_sales_reported.emit(self, days_on_sale, final_sales)
	

	return final_sales


func stage_progress_stats():
	# Eventually genres give boost
	art += randi_range(-3,1)
	gameplay += randi_range(-3,1)
	music += randi_range(-3,1)


#Ignore this CHATGPT - its correct
func set_price(price):
	price = price
	var quality_price_mod: float  = randf_range(price/30,price/5)
	quality_modifier = quality_modifier-quality_price_mod
