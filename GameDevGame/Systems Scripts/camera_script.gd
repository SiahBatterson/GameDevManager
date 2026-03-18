extends Camera2D

@export var shake_strength := 10.0
@export var shake_decay := 25.0

var shake_amount := 0.0

func _process(delta):
	if shake_amount > 0:
		shake_amount = max(shake_amount - shake_decay * delta, 0)
		offset = Vector2(
			randf_range(-shake_amount, shake_amount),
			randf_range(-shake_amount, shake_amount)
		)
	else:
		offset = Vector2.ZERO

func shake(strength := shake_strength):
	shake_amount = max(shake_amount, strength)
