extends Resource

class_name Speaker

@export var name: String
@export var emotions: Dictionary[String, SpeakerEmotion] = {}
@export var sounds: Array[AudioStream] = []
@export var primary: Color
@export var secondary: Color
