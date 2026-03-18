extends Control

var employee: Resource
var cafe: Resource
var star_prefab = preload("res://Scenes/star_for_rating.tscn")

func setup(emp: Resource) -> void:
	employee = emp
	$Name.text = employee.name
	_update_rating()

func _update_rating() -> void:
#	$RatingContainer.queue_free_children()
	for i in range(employee.rating):
		var star = star_prefab.instantiate()
		star.scale = Vector2(40, 40)
		$RatingContainer.add_child(star)

func increase_rating():
	employee.rating += 1
	_update_rating()
	
func _on_fire_pressed() -> void:
	# Remove from data FIRST
	if cafe and employee:
		cafe.employee_list.erase(employee)
		Tools.save_player_data()

	# Then remove UI
	queue_free()
