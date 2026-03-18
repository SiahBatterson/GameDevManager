extends Label

@onready var sell_button = $"../SellCoffeeButton"  # adjust path to the button

func _ready():
	# Initialize text
	Tools.connect("update_money_label",Callable(self,"_update_money_label"))
	_update_money_label()
	
	# Connect to the button’s signal
	if sell_button.has_signal("coffee_sold"):
		sell_button.connect("coffee_sold", Callable(self, "_update_money_label"))

func _update_money_label():
	#print("called")
	var rounded = round(Tools.PlayerData.money * 10) / 10.0
	text = str(rounded) + "$"
