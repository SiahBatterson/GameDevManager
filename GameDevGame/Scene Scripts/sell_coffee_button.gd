extends TextureButton

signal coffee_sold

func _ready():
	# Set pivot to center
	pivot_offset = size / 2
	
	# Connect click
	pressed.connect(_on_button_pressed)

func _on_button_pressed():
	Tools.sell_coffee()
	emit_signal("coffee_sold")
	
	# Animate scale from center
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2(.53, .53), 0.05)
	tween.tween_property(self, "scale", Vector2(.5, .5), 0.1).set_delay(0.01)
	Tools.create_popup("Sold Coffee")
