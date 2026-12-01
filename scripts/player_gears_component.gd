extends Node

class_name PlayerGearsComponent

signal auto_shifted

enum ShiftResult {
	PERFECT,
	NORMAL,
	MISS,
	IGNORE
}

@export var gears: Array[PlayerGearMeta] = []
@export var brake_deceleration: float
@export var dirt_max_speed: float
@export var boost_speed: float
@export var miss_speed: float

var gear_index: int = 0
var speed: float = 0
var next_gear_percentage: float = 0

var is_shift_allowed: bool:
	get():
		return gear_index < gears.size() && next_gear_percentage >= SHIFT_UP_THRESHOLD_MIN_PERCENTAGE

var is_max_gear: bool:
	get():
		return gear_index == (gears.size() - 1)

var top_max_speed: float:
	get():
		return gears[-1].max_speed
		
var current_max_speed: float:
	get():
		return gears[gear_index].max_speed

const SHIFT_UP_THRESHOLD_MIN_PERCENTAGE: float = 14.0/21.0 - 0.1
const SHIFT_UP_THRESHOLD_OVER_MIN_PERCENTAGE: float = 18.0/21.0

func process(direction: int, is_dirt: bool, delta: float):
	var gear_meta = gears[gear_index]
	
	if is_dirt:
		if direction > 0 && speed < dirt_max_speed:
			speed += gear_meta.acceleration * delta
		elif direction < 0:
			speed -= brake_deceleration * delta
		else:
			speed -= gear_meta.dirt_friction * delta
		var min_speed = 0.0 if gear_index == 0 else gears[gear_index - 1].max_speed
		speed = clampf(speed, 0, gear_meta.max_speed)
		next_gear_percentage = clampf(
			inverse_lerp(min_speed, gear_meta.max_speed, speed),
			0.0, 
			1.0
		)
	else:
		if direction > 0:
			speed += gear_meta.acceleration * delta
		elif direction < 0:
			speed -= brake_deceleration * delta
		else:
			speed -= gear_meta.friction * delta
			
		var min_speed = 0.0 if gear_index == 0 else gears[gear_index - 1].max_speed
		speed = clampf(speed, 0.0, gear_meta.max_speed)
		next_gear_percentage = clampf(
			inverse_lerp(min_speed, gear_meta.max_speed, speed),
			0.0, 
			1.0
		)
		
	if speed < gear_meta.min_speed:
		_shift_down()
		auto_shifted.emit()
	
func shift(_direction: int) -> ShiftResult:
	return _shift_up()
		
func _shift_down() -> ShiftResult:
	if gear_index == 0:
		return ShiftResult.IGNORE
	gear_index -= 1
	next_gear_percentage = SHIFT_UP_THRESHOLD_MIN_PERCENTAGE
	return ShiftResult.NORMAL

func _shift_up() -> ShiftResult:
	if gear_index + 1 >= gears.size(): 
		return ShiftResult.IGNORE
	if next_gear_percentage < SHIFT_UP_THRESHOLD_MIN_PERCENTAGE:
		speed -= miss_speed
		return ShiftResult.MISS
	gear_index += 1
	if next_gear_percentage >= SHIFT_UP_THRESHOLD_MIN_PERCENTAGE && next_gear_percentage <= SHIFT_UP_THRESHOLD_OVER_MIN_PERCENTAGE:
		speed = gears[gear_index - 1].max_speed + boost_speed
		return ShiftResult.PERFECT
	else:
		speed = gears[gear_index - 1].max_speed
		return ShiftResult.NORMAL
