extends Control

var stage: int

func _ready():
	DevelopmentTracker.connect("show_stage_progress",Callable(self,"show_self"))
	DevelopmentTracker.connect("hide_stage_progress",Callable(self,"hide_self"))
	if DevelopmentTracker.current_project != null:
		stage = DevelopmentTracker.current_project.Stage

func show_self():
	self.visible = true

func hide_self():
	self.visible = false

func _process(delta):
	if DevelopmentTracker.current_project != null:
		$TextureProgressBar.value = DevelopmentTracker.current_project.Stage_Progress

func setup_stage_window():
	pass
