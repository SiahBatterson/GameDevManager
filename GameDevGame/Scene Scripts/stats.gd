extends ColorRect

func _process(delta: float) -> void:
	$"$".text = "Current Balance: " + str(int(Tools.PlayerData.money)) + "$"
