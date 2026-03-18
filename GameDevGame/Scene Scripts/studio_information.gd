extends Control

func _process(delta):
	var player =  Tools.PlayerData
	$"Studio Name".text = player.Studio_Name
	$Fans.text = str(player.fans)
	$StudioRating.text = str(Tools.PlayerData.studio_success) + "/10"