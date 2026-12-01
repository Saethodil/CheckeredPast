extends Camera2D

class_name RaceCamera

enum State {
	LOCKED,
	LAGGING,
	CATCHING
}

@export var target: CharacterBody2D
@export var deadzone_size: Vector2 = Vector2(20, 10)
@export var deadzone_offset: Vector2 = Vector2(-155, 0)
@export var boost_lag_time: float = 0.3
@export var boost_lag_speed: float = 4.0
@export var boost_settle_distance: float = 4.0
@export var boost_catchup_speed: float = 60.0

var state: State = State.LOCKED
var lag_tween: Tween
var catchup_speed: float

const VIEWPORT_SIZE = Vector2(320, 180)
const INITIAL_OFFSET_PADDING = Vector2(0, 5)

func _ready():
	make_current()

func set_bounds(bounds: Rect2, road_width: float):
	set_limit(SIDE_BOTTOM, int(bounds.end.y + INITIAL_OFFSET_PADDING.y))
	set_limit(SIDE_LEFT, int(bounds.position.x))
	set_limit(SIDE_RIGHT, int(bounds.end.x))
	set_limit(SIDE_TOP, int(bounds.position.y - VIEWPORT_SIZE.y + road_width + INITIAL_OFFSET_PADDING.y))

func boost():
	state = State.LAGGING
	
	if lag_tween:
		lag_tween.kill()
	
	catchup_speed = boost_lag_speed
	lag_tween = create_tween()
	lag_tween.tween_property(self, "catchup_speed", boost_catchup_speed, boost_lag_time)
	lag_tween.tween_callback(func(): state = State.CATCHING)
	
func _physics_process(delta: float) -> void:
	if !target: return
	
	var current_position = global_position + deadzone_offset
	var deadzone_half_size = deadzone_size / 2.0
	var target_displacement = target.global_position - current_position
	var movement_delta = Vector2(
		target_displacement.x - clampf(target_displacement.x, -deadzone_half_size.x, deadzone_half_size.x),
		target_displacement.y - clampf(target_displacement.y, -deadzone_half_size.y, deadzone_half_size.y)
	)
	var target_position = global_position + movement_delta

	match state:
		State.LOCKED:
			global_position = target_position
		State.LAGGING:
			global_position = global_position.lerp(target_position, 1.0 - exp(-catchup_speed * delta))
		State.CATCHING:
			global_position = global_position.lerp(target_position, 1.0 - exp(-catchup_speed * delta))
			if global_position.distance_to(target_position) <= boost_settle_distance:
				state = State.LOCKED
