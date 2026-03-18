extends Resource

@export var Event_title: String
@export var event_desc: String
@export var choice1: String
@export var choice2: String
@export var correct_choice: String

@export var quality_reward: float
@export var quality_chance_reward: float
@export var gameplay_reward: float
@export var art_reward: float
@export var music_reward: float

@export var cost: int

@export var randomize_rewards: bool

@export var quality_pen: float
@export var quality_chance_pen: float
@export var gameplay_pen: float
@export var art_pen: float
@export var music_pen: float

@export var id: int

func random():
	if !randomize_rewards:
		return
	quality_reward = randf_range(0.1,0.9)
	quality_chance_reward = randf_range(0.05,0.15)
	gameplay_reward = randi_range(1,5)
	art_reward = randi_range(1,5)
	music_reward = randi_range(1,5)

	quality_pen = quality_reward
	quality_chance_pen = quality_chance_reward
	gameplay_pen = gameplay_reward
	art_pen = art_reward
	music_pen = music_reward