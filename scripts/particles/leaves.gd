extends CanvasLayer

class_name Leaves

@onready var slow_leaves = $SlowLeaves
@onready var medium_leaves = $MediumLeaves
@onready var fast_leaves = $FastLeaves

var _enabled: bool = false
var enabled: bool:
	get():
		return _enabled
	set(value):
		_enabled = value

var _speed: int
var speed: int:
	get():
		return _speed
	set(value):
		_speed = value

const MEDIUM_SPEED_THRESHOLD: int = 100
const HIGH_SPEED_THRESHOLD: int = 200

func _process(_delta: float) -> void:
	if enabled:
		if speed < MEDIUM_SPEED_THRESHOLD:
			slow_leaves.emitting = true
			medium_leaves.emitting = false
			fast_leaves.emitting = false
		elif speed > HIGH_SPEED_THRESHOLD:
			slow_leaves.emitting = false
			medium_leaves.emitting = false
			fast_leaves.emitting = true
		elif speed > MEDIUM_SPEED_THRESHOLD:
			slow_leaves.emitting = false
			medium_leaves.emitting = true
			fast_leaves.emitting = false
