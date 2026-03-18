extends Control

var text: String

func _ready() -> void:
	var tween = create_tween()
	$Label.text = text
	# This tween_property call is added to the queue first.
	var random_x = randi_range(-300,300)
	var random_y = randi_range(-90,90)
	var offset = Vector2(random_x,random_y)
	self.position = self.position+offset
	var tween_pos = self.position
	tween_pos += Vector2(0,-300)
	tween.tween_property(self, "position", tween_pos,2.0)
	
	# 3. Use .set_parallel() to make the next tween_property call run at the same time
	# The property to control alpha is "modulate:a" for most 2D nodes.
	tween.set_parallel(true).tween_property(self, "modulate:a", 0.0, 1.5)
	
	# Optional: chain other properties or add easing/transitions
	# For example, you can set the transition type and easing for the whole tween
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)	
	tween.finished.connect(queue_free)
	
func set_font_size(size):
	$Label.add_theme_font_size_override("font_size",size)
