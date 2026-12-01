extends CanvasLayer

class_name Snow

@onready var slow_snow = $SlowSnow
@onready var medium_snow = $MediumSnow
@onready var fast_snow = $FastSnow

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
			slow_snow.emitting = true
			medium_snow.emitting = false
			fast_snow.emitting = false
		elif speed > HIGH_SPEED_THRESHOLD:
			slow_snow.emitting = false
			medium_snow.emitting = false
			fast_snow.emitting = true
		elif speed > MEDIUM_SPEED_THRESHOLD:
			slow_snow.emitting = false
			medium_snow.emitting = true
			fast_snow.emitting = false
