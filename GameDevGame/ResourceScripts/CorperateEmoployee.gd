extends Resource

class_name CorperateEmployee

#Salary (DUH)
@export var Salary: int

#0-100%
@export var loyalty: float

#General Intelligence Rating 0-100%
@export var intelligence: int

#Rating (this number is loosely based on other vars but is obscured) 1-5
@export var rating: float

#Another 1-100 value this paired with loyalty
@export var satisfaction: int


@export var is_quit: bool

func generate_corperate_employee():
	loyalty = randi_range(1,10)
	intelligence = randi_range(1,10)
	calc_rating()
	var salary_bloat = randf_range(1,3.1)
	Salary = (rating*10000)*salary_bloat
	

func calc_rating():
	var crypt1
	var crypt2
	crypt1 = randf_range(0.8,1.2)
	crypt2 = randf_range(0.8,1.2)
	var crypt_loyalty = loyalty*crypt1
	var crypt_intel = intelligence*crypt2
	var rating_crypt = randf_range(0.8,1.2)
	rating = (2/(crypt_intel+crypt_loyalty))*rating_crypt
	
func roll_int() -> int:
	var return_int = randi_range(1,intelligence)
	return return_int
	
func quit_caluclator():
	if satisfaction < loyalty:
		var quit_check = randi_range(1,10)
		if quit_check >= 5:
			is_quit = true
		
