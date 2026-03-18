extends Button

@export var shop_ui_panel: Node
var origin_pos
var shop_shown = false

func _ready() -> void:
	origin_pos = shop_ui_panel.position

func openShop():
	if !shop_shown:
		var tween = create_tween()
		var current_pos = shop_ui_panel.position
		var shop_open_pos = current_pos + Vector2(0,-2256)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(shop_ui_panel, "position", shop_open_pos, 0.3)
		print("Pos")
		shop_shown = true
	else:
		shop_shown = false
		var tween = create_tween()
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(shop_ui_panel, "position", origin_pos, 0.3)
		print("Pos")
