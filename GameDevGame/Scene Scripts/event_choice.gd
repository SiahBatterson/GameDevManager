extends Button

var broadcast
signal choice_made(choice)

func _ready() -> void:
	await get_tree().create_timer(0.5).timeout
	broadcast = self.text
	self.pressed.connect(broadcast_press)

func broadcast_press() -> void:
	print("BROADCAST: " + broadcast)
	choice_made.emit(broadcast)
	pass
