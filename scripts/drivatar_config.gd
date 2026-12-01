extends Resource

class_name DrivatarConfig

@export var name: String
@export var body_color: Color
@export var stripe_color: Color
@export var max_speed: float
@export var start_speed: float
@export var min_target_speed: float
@export var break_decleration: float
@export var acceleration: float
@export var turn_speed: float
@export_range(0, 1) var skill_ratio: float

var inverted_skill_ratio: float:
	get():
		return 1.0 - skill_ratio
