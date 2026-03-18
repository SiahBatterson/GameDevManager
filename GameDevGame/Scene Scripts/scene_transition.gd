extends Control

@onready var fade_rect: ColorRect = $ColorRect

const FADE_TIME := 0.35
var is_transitioning := false

func _ready():
	fade_rect.visible = true
	fade_rect.modulate.a = 0.0

func change_scene(scene_path: String) -> void:
	if is_transitioning:
		return
	is_transitioning = true

	await fade_to_black()
	get_tree().change_scene_to_file(scene_path)
	await get_tree().process_frame
	await fade_from_black()

	is_transitioning = false

func fade_to_black():
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(fade_rect, "modulate:a", 1.0, FADE_TIME)
	await tween.finished

func fade_from_black():
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(fade_rect, "modulate:a", 0.0, FADE_TIME)
	await tween.finished
