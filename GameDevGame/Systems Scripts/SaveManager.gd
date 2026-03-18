extends Node

const SAVE_PATH     = "user://SaveData.tres"
const TEMPLATE_PATH = "res://Resources/Core Resources/PlayerData.tres"
const CONFIG_PATH   = "res://Resources/Core Resources/Configuration_File.tres"


func load_player_data() -> PlayerData:
	if FileAccess.file_exists(SAVE_PATH):
		var data = ResourceLoader.load(SAVE_PATH) as PlayerData
		if data:
			print("SaveManager: save loaded")
			return data

	var template = ResourceLoader.load(TEMPLATE_PATH)
	if template:
		print("SaveManager: loading template")
		return template.duplicate(true)

	push_error("SaveManager: no save or template found")
	return PlayerData.new()


func save(data: PlayerData):
	if not data:
		return
	var err = ResourceSaver.save(data, SAVE_PATH)
	if err != OK:
		push_error("SaveManager: save failed (%d)" % err)


func load_config() -> Resource:
	if FileAccess.file_exists(CONFIG_PATH):
		return ResourceLoader.load(CONFIG_PATH)
	push_error("SaveManager: config not found")
	return null


func new_game():
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(SAVE_PATH)
	print("SaveManager: save wiped")