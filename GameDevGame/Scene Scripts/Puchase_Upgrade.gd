extends Button

@export var upgrade: String
var cost: int = 0

func setup(u):
	upgrade = u.upgrade_name
	update_cost()

func onPress():
	Tools.purchase_upgrade(upgrade)

@export var upgrade_name: String = ""

func _process(delta: float) -> void:
	update_cost()
	if $Label.text.length() > 10:
		$Label.add_theme_font_size_override("font_size",40)

func update_cost():
	upgrade_name = upgrade
	if upgrade_name == "":
		text = ""
		return

	var u = Tools.ALL_UPGRADES.get(upgrade_name)
	if u == null:
		text = ""
		return

	var owned = Tools.upgrade_count.get(upgrade_name, 0)
	var ui_cost = u.get_variable_cost(owned)

	$cost.text = str(ui_cost) + "$"
	$Label.text = upgrade_name
