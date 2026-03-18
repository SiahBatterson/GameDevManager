extends Label

@export var upgrade_name: String = ""

func _process(delta: float) -> void:
	var node = get_parent().get_parent()
	if node == null:
		self.text = "0"
		return

	# Only access upgrade if it exists
	if typeof(node.upgrade) != TYPE_STRING:
		self.text = "0"
		return

	upgrade_name = node.upgrade
	self.text = str(Tools.upgrade_count.get(upgrade_name, 0))
