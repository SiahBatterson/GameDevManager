extends Node

var PlayerData: PlayerData
var Config: Resource

var dev_paused = false
var pause_time = false

signal money_changed(new_total: float)
signal update_money_label
signal show_debug
signal day_length_ready

signal daily_sales_reported(project: Project, day: int, sales: int)


# ==========================================================
# Ready
# ==========================================================

func _ready():
	PlayerData = SaveManager.load_player_data()
	Config = SaveManager.load_config()
	EconomyManager.init_economy()
	day_length_ready.emit()
	print("Studio: %s | Money: %.2f" % [PlayerData.Studio_Name, PlayerData.money])


# ==========================================================
# Money
# ==========================================================

func change_money(amount: float, reason: String = ""):
	if amount == 0:
		return
	PlayerData.money += amount
	print("Money %+.2f [%s] → %.2f" % [amount, reason, PlayerData.money])
	money_changed.emit(PlayerData.money)
	update_money_label.emit()


func not_enough_money():
	var cameras = get_tree().get_nodes_in_group("Camera")
	if cameras.is_empty():
		return
	cameras[0].shake()
	var popup = load("res://Resources/popup.tscn").instantiate()
	add_child(popup)
	popup.popup("Not enough money!")


# ==========================================================
# Helpers
# ==========================================================

func tween_to_right(node: Node, distance: float = 100, duration: float = 0.5, easing = Tween.EASE_IN_OUT):
	var tween = node.get_tree().create_tween()
	tween.tween_property(node, "position:x", node.position.x + distance, duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(easing)
	tween.finished.connect(node.queue_free)
	return tween


# ==========================================================
# Debug
# ==========================================================

func _process(_delta):
	if Input.is_action_just_pressed("ui_accept"):
		change_money(100.0, "debug")
