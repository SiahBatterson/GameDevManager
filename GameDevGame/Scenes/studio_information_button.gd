extends TextureButton

@export var panel: Control
var toggle_on = false

func summon_information():
	var on
	if toggle_on: 
		on = Vector2(0, -1060)
		toggle_on = false
	else:
		on = Vector2(0, 1060)
		toggle_on = true
	var screen = panel
	var tween = get_tree().create_tween()
	tween.tween_property(screen, "position", screen.position - on, 0.2)
