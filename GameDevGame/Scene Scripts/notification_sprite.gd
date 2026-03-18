extends Sprite2D

func _ready():
	var tween = get_tree().create_tween()
	var get_pos = Vector2(self.position.x,self.position.y)
	var new_poso = get_pos
	new_poso.y -= 700
	tween.tween_property(self, "position", new_poso, .8)
	tween.tween_callback(self.queue_free)