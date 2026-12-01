extends CharacterBody2D

class_name Player

signal shift_reached
signal gear_shifted(direction: int, perfect: bool)
signal waypoint_reached(index: int)

enum State {
	WAITING,
	DRIVING
}

@export var min_limit_position: float = INT32_MIN
@export var max_limit_position: float = INT32_MAX
@export var turn_max_speed: float = 200
@export var turn_acceleration: float = 200
@export var turn_friction: float = 400

@onready var shift_debounce_timer: Timer = $ShiftDebounceTimer
@onready var appearance: CarAppearance = $CarAppearance
@onready var rainbow: CPUParticles2D = $Rainbow
@onready var puff: CPUParticles2D = $Puff
@onready var gears: PlayerGearsComponent = $GearsComponent
@onready var gear_progress_bar: PlayerGearProgressBar = $GearProgressBar
@onready var sfx_engine_active1: AudioStreamPlayer = $SFX/EngineActive
@onready var sfx_engine_active2: AudioStreamPlayer = $SFX/EngineActive2
@onready var sfx_shift: AudioStreamPlayer = $SFX/Shift
@onready var sfx_boost: AudioStreamPlayer = $SFX/Boost
@onready var sfx_dirt: AudioStreamPlayer = $SFX/Dirt
@onready var sfx_miss: AudioStreamPlayer = $SFX/Miss
@onready var target_waypoint: RoadWaypoint
@onready var dirt_finder: Area2D = $DirtFinder
@onready var road_finder: Area2D = $RoadFinder

const KMH_SCALE_FACTOR = 0.75

var _is_throttle_allowed = true
var is_throttle_allowed: bool:
	get():
		return _is_throttle_allowed
	set(value):
		_is_throttle_allowed = value
		if is_node_ready():
			_update_gear_progress_bar_visibility()

var _state: State = State.WAITING
var state: State:
	get():
		return _state
	set(value):
		_state = value
		if is_node_ready():
			_on_state_changed(_state)

var max_speed: float
var current_speed_kmh: float:
	get():
		return gears.speed * KMH_SCALE_FACTOR
		
var is_dirt = false
var is_road = false
var has_reached_shift = false

func _ready():
	max_speed = gears.top_max_speed
	_update_gear_progress_bar_visibility()
	appearance.update_theme(Color("#b23657"), Color("#e5efef"))
	_on_state_changed(state)

func _physics_process(delta: float):
	_handle_input(delta)
	_handle_engine()
	
	gear_progress_bar.value = gears.next_gear_percentage
	
	if !has_reached_shift && gears.is_shift_allowed:
		has_reached_shift = true
		shift_reached.emit()
		
	if is_dirt:
		if is_zero_approx(velocity.x):
			sfx_dirt.stop()
			appearance.dirt_ended()
		elif !sfx_dirt.playing:
			sfx_dirt.play()
			appearance.dirt_started()
	
	if target_waypoint && global_position.x >= target_waypoint.global_position.x:
		waypoint_reached.emit(target_waypoint.index)
		target_waypoint = target_waypoint.next_waypoint

func _handle_input(delta: float):
	if !is_throttle_allowed: return
	
	var horizontal_input_direction = Input.get_axis("ui_left", "ui_right")
	gears.process(horizontal_input_direction, is_dirt, delta)

	match state:
		State.DRIVING:
			if Input.is_action_just_pressed("shift") && shift_debounce_timer.is_stopped():
				_on_gear_shift_requested(horizontal_input_direction)
			velocity.x = gears.speed
			_handle_vertical_input(delta)
			move_and_slide()
			appearance.animation_player.speed_scale = velocity.x / max_speed * 2
			global_position.y = clampf(global_position.y, min_limit_position, max_limit_position)

func _handle_vertical_input(delta: float):
	var input_direction = Input.get_axis("ui_up", "ui_down")
	
	var target_speed: float
	var acceleration_factor: float
	var horizontal_speed_ratio = clampf(abs(velocity.x) / max_speed, 0, 1)
	
	if input_direction == 0:
		target_speed = 0
		acceleration_factor = turn_friction
	else:
		target_speed = turn_max_speed * input_direction
		acceleration_factor = turn_acceleration * horizontal_speed_ratio
	
	velocity.y = move_toward(velocity.y, target_speed, acceleration_factor * delta)
	velocity.y = clampf(velocity.y, -turn_max_speed * horizontal_speed_ratio, turn_max_speed * horizontal_speed_ratio)

func _handle_engine():
	if gears.speed == 0:
		sfx_engine_active1.stop()
		sfx_engine_active2.stop()
	elif !sfx_engine_active1.playing:
		sfx_engine_active1.play()
		sfx_engine_active2.play(2.0)
	
	var gear_speed_pitch_scale = (gears.next_gear_percentage * 1.0) + 1.0
	var gear_index_pitch_scale = (2.0 * (float(gears.gear_index) / float(gears.gears.size())))
	sfx_engine_active1.pitch_scale = gear_speed_pitch_scale + gear_index_pitch_scale
	sfx_engine_active2.pitch_scale = sfx_engine_active1.pitch_scale * 1.05

func _update_gear_progress_bar_visibility():
	gear_progress_bar.visible = is_throttle_allowed

func _on_state_changed(new_state: State):
	match new_state:
		State.DRIVING:
			appearance.drive()

func _on_gears_component_auto_shifted() -> void:
	shift_debounce_timer.stop()
	_on_gear_shifted(-1, false)
	
func _on_gear_shift_requested(direction: int):
	var shift_result = gears.shift(direction)
	if shift_result == PlayerGearsComponent.ShiftResult.MISS:
		sfx_miss.play()
	elif shift_result != PlayerGearsComponent.ShiftResult.IGNORE:
		shift_debounce_timer.start()
		sfx_shift.play()
		var is_perfect = shift_result == PlayerGearsComponent.ShiftResult.PERFECT
		if is_perfect:
			puff.emitting = true
			sfx_boost.play()
		appearance.flash()
		_on_gear_shifted(direction, is_perfect)
		gear_shifted.emit(direction, is_perfect)

func _on_gear_shifted(direction: int, perfect: bool):
	gear_progress_bar.gear = gears.gear_index
	gear_progress_bar.is_max = gears.is_max_gear
	rainbow.emitting = gears.is_max_gear
	gear_shifted.emit(direction, perfect)
	
func _on_dirt_finder_area_entered(_area: Area2D) -> void:
	if !sfx_dirt.playing:
		sfx_dirt.play()
	is_dirt = true
	appearance.dirt_started()

func _on_dirt_finder_area_exited(_area: Area2D) -> void:
	if dirt_finder.has_overlapping_areas(): return
	if !is_road: return
	is_dirt = false
	sfx_dirt.stop()
	appearance.dirt_ended()

func _on_road_finder_area_entered(_area: Area2D) -> void:
	is_road = true
	is_dirt = false
	sfx_dirt.stop()
	appearance.dirt_ended()

func _on_road_finder_area_exited(_area: Area2D) -> void:
	if road_finder.has_overlapping_areas(): return
	is_road = false
