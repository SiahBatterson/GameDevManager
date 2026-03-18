extends Control

func popup(text):
	$Label.text = text
	var tween = get_tree().create_tween()
	tween.tween_property(self, "position", position + Vector2(0, -900), 0.9)
	tween.tween_callback(queue_free)