extends VBoxContainer

var manager   # reference to your shop manager node
var button_scene := preload("res://Scenes/UpgradeButton.tscn")

func _ready():
	manager = Tools
	Tools.connect("clear_shop_upgrades",Callable(self,"clear_child"))

	# timer that refreshes shop every 1 second
	var t := Timer.new()
	t.wait_time = 1.0
	t.one_shot = false
	#t.timeout.connect(update_shop_buttons)
	add_child(t)
	t.start()

	#update_shop_buttons()  # initial fill
	
func clear_child(parent_node):
	for child in get_children():
		child.queue_free()
		
""" 
func update_shop_buttons():
	if manager == null:
		return

	# Clear existing buttons
	for child in get_children():
		child.queue_free()

	# Add buttons for unlocked upgrades
	for upgrade_name in manager.ALL_UPGRADES.keys():
		var u = manager.ALL_UPGRADES[upgrade_name]

		if manager.is_upgrade_unlocked(u):
			var btn = button_scene.instantiate()
			btn.setup(u)  # your method to load upgrade data into the UI
			add_child(btn)
			
"""	
