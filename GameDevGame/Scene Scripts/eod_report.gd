extends Control


func create_eod(made,spent):
	$Made_Label/Amount.text = str(made) + "$"
	$Spent_label/Amount.text = str(spent) + "$"
	pass
	
func proceed_day():
	var tween = get_tree().create_tween()
	var get_pos = Vector2(self.position.x,self.position.y)
	var new_poso = get_pos
	new_poso.x += 300
	tween.tween_property(self, "position", new_poso, 0.2)
	tween.tween_callback(self.queue_free)
	Tools.start_day()
