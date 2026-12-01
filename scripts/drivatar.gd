extends CharacterBody2D

class_name Drivatar

enum State {
	WAITING,
	DRIVING
}

@export var debug = false
@export var config: DrivatarConfig

@onready var waypoint_deviation_flip_timer: Timer = $WaypointDeviationFlipTimer
@onready var appearance: CarAppearance = $CarAppearance
@onready var debug_target_sprite: Sprite2D = $DebugTargetSprite
@onready var dirt_finder: Area2D = $DirtFinder

var is_dirt: bool = false
var adjusted_target_position: Vector2
var target_waypoint: RoadWaypoint
var target_speed: float
var waypoint_deviation_step: float
var waypoint_deviation_limit: float
var waypoint_deviation_weight: float
var waypoint_deviation_start_index: int = -1

const WAYPOINT_DEVIATION_STEP_MIN = 0.01
const WAYPOINT_DEVIATION_STEP_MAX = 0.20

const WAYPOINT_DEVIATION_LIMIT_MIN = 0.1
const WAYPOINT_DEVIATION_LIMIT_MAX = 1.0

const DIRT_SPEED_SCALE_FACTOR = 0.5

var _state: State = State.WAITING
var state: State:
	get():
		return _state
	set(value):
		_state = value
		if is_node_ready():
			_on_state_changed(_state)

func _ready():
	_on_state_changed(state)
	target_speed = config.max_speed
	waypoint_deviation_step = lerpf(
		WAYPOINT_DEVIATION_STEP_MIN, 
		WAYPOINT_DEVIATION_STEP_MAX, 
		config.inverted_skill_ratio
	)
	waypoint_deviation_limit = lerpf(
		WAYPOINT_DEVIATION_LIMIT_MIN,
		WAYPOINT_DEVIATION_LIMIT_MAX,
		config.inverted_skill_ratio
	)
	
	if debug:
		debug_target_sprite.modulate = config.stripe_color
		debug_target_sprite.modulate.a = 0.5
		debug_target_sprite.show()
		
	appearance.update_theme(config.body_color, config.stripe_color)

func update_waypoint_if_needed():
	if global_position.x >= adjusted_target_position.x:
		if target_waypoint.next_waypoint:
			set_target_waypoint(target_waypoint.next_waypoint)
		else:
			target_waypoint = null

func set_target_waypoint(waypoint: RoadWaypoint):
	target_waypoint = waypoint
	
	if waypoint_deviation_start_index == -1:
		waypoint_deviation_start_index = waypoint.index + 2
	
	if waypoint.index >= waypoint_deviation_start_index:
		waypoint_deviation_weight += randf_range(-waypoint_deviation_step, waypoint_deviation_step)
		waypoint_deviation_weight = clampf(waypoint_deviation_weight, -waypoint_deviation_limit, waypoint_deviation_limit)
		
	adjusted_target_position = waypoint.get_adjusted_target_position(waypoint_deviation_weight)
	debug_target_sprite.global_position = adjusted_target_position
	target_speed = lerp(config.min_target_speed, config.max_speed, waypoint.turn_radius_factor)
	
func _physics_process(delta: float):
	if !target_waypoint: 
		velocity = velocity.move_toward(Vector2.ZERO, config.break_decleration * delta)
		move_and_slide()
		return
	
	var target_direction = global_position.direction_to(adjusted_target_position)
	var acceleration = config.acceleration if velocity.x < target_speed else config.break_decleration
	var dirt_factor: float = 1.0 if !is_dirt else DIRT_SPEED_SCALE_FACTOR
	velocity = Vector2(
		move_toward(velocity.x, target_direction.x * target_speed * dirt_factor, acceleration * delta),
		target_direction.y * config.turn_speed
	)
	move_and_slide()
	
	update_waypoint_if_needed()
	
	appearance.animation_player.speed_scale = velocity.x / config.max_speed * 2
	
func _restart_deviation_flip_timer():
	waypoint_deviation_flip_timer.wait_time = randf_range(2.0, 3.5)
	waypoint_deviation_flip_timer.start()

func _on_state_changed(new_state: State):
	match new_state:
		State.WAITING:
			waypoint_deviation_flip_timer.stop()
			set_physics_process(false)
		State.DRIVING:
			_restart_deviation_flip_timer()
			velocity.x = config.start_speed
			appearance.drive()
			set_physics_process(true)

func _on_waypoint_deviation_flip_timer_timeout() -> void:
	if randf() < config.inverted_skill_ratio:
		waypoint_deviation_weight *= -1
	_restart_deviation_flip_timer()


func _on_dirt_finder_area_entered(_area: Area2D) -> void:
	is_dirt = true
	appearance.dirt_started()

func _on_dirt_finder_area_exited(_area: Area2D) -> void:
	if dirt_finder.has_overlapping_areas(): return
	is_dirt = false
	appearance.dirt_ended()
