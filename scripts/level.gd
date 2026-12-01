extends Resource

class_name Level

enum VFX {
	LEAVES,
	SNOW,
	NONE
}

@export var segments: Array[LevelSegment] = []
@export var drivatars: Array[DrivatarConfig] = []
@export var background: Texture2D
@export var music: String
@export var vfx: VFX = VFX.NONE

func get_road_slots() -> Array[RoadSlot]:
	var slots: Array[RoadSlot] = []
	for segment in segments:
		for repeat_index in range(segment.repeat_count + 1):
			slots.append(segment.slot)
	return slots
		
