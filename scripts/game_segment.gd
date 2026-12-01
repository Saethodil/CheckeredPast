extends Resource

class_name GameSegment

enum Type {
	RACE,
	CUTSCENE,
	TUTORIAL
}

@export var type: Type
@export var race_level: Level
@export var cutscene_index: int = -1
