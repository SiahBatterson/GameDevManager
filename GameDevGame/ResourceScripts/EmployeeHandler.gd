extends Node

func check_quit():
	for i in Tools.PlayerData.corperate_employees:
		if i.is_quit == true:
			print(str(i) + " quit the company")
			Tools.PlayerData.corperate_employees.erase(i)
		
