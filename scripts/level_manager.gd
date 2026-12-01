extends Node

class_name LevelManager

@export var level: Level
@export var road_container: Node2D
@export var waypoint_container: Node2D
@export var waypoint_interval: float = 50
@export var drivatar_turn_radius_curve: Curve
@export var drivatar_container: Node2D
@export var drivatar_max_waypoint_deviation_left: float = 15
@export var drivatar_max_waypoint_deviation_right: float = 10
@export var ideal_path: Path2D
@export var ideal_path_follow: PathFollow2D

signal sign_started(sign: Texture2D, background: Texture2D, direction: int)
signal sign_ended()
signal finished(road: Road)

var is_finished = false
var drivatars: Array[Drivatar] = []
var roads: Array[Road] = []
var road_slots: Array[RoadSlot] = []
var bounds: Rect2 = Rect2(Vector2.ZERO, Vector2.ZERO)
var waypoints: Array[RoadWaypoint] = []
var sign_road_index: int = -1

var start_position: Vector2:
	get():
		if roads.is_empty() || waypoints.is_empty(): return Vector2.ZERO
		
		return Vector2(
			roads[0].entrance_marker.global_position.x + START_POSITION_OFFSET,
			waypoints[0].get_adjusted_target_position(-0.5).y
		)

const START_POSITION_OFFSET = 5
const SIGN_LOOK_AHEAD_START_OFFSET = 3
const SIGN_LOOK_AHEAD_END_OFFSET = 1
const WAYPOINT_SCENE = preload("res://scenes/roads/road_waypoint.tscn")
const DRIVATAR_SCENE = preload("res://scenes/drivatars/drivatar.tscn")

func setup():
	await _add_roads()
	ideal_path.curve = _create_ideal_path()
	await _add_waypoints()
	await _add_drivatars()
	
func _add_roads():
	road_slots = level.get_road_slots()
	var marker_position = Vector2.ZERO

	for road_slot_index in range(road_slots.size()):
		var road_slot = road_slots[road_slot_index]
		var road = _create_road(road_slot, road_slot_index) as Road
		road_container.add_child(road)
		roads.append(road)
		
		if !road.is_node_ready():
			await road.ready
			
		if road_slot_index == road_slots.size() - 1:
			road.show_flag()

		var offset =  marker_position - road.entrance_marker.global_position
		road.position += offset
		marker_position = road.exit_marker.global_position
				
		var road_bounds = road.road_sprite.global_transform * road.road_sprite.get_rect()
		bounds = bounds.merge(road_bounds)

func _add_waypoints():
	ideal_path_follow.progress = waypoint_interval
	var curve_length = ideal_path.curve.get_baked_length()
	while ideal_path_follow.progress < curve_length:
		var waypoint = _create_waypoint()
		waypoint_container.add_child(waypoint)
		waypoints.append(waypoint)
		ideal_path_follow.progress += waypoint_interval

	for waypoint in waypoints:
		if !waypoint.is_node_ready():
			await waypoint.ready
			
	var waypoint_size = waypoints.size()
	var min_turn_radius = RoadWaypoint.MAX_TURN_RADIUS
	for waypoint_index in range(waypoint_size):
		var waypoint = waypoints[waypoint_index]
		waypoint.setup(
			null if waypoint_index == 0 else waypoints[waypoint_index - 1],
			null if waypoint_index == (waypoint_size - 1) else waypoints[waypoint_index + 1],
			waypoint_index
		)
		min_turn_radius = min(min_turn_radius, waypoint.turn_radius)
		
	if min_turn_radius == RoadWaypoint.MAX_TURN_RADIUS:
		min_turn_radius = 0

	for waypoint in waypoints:
		waypoint.setup_turn_radius_factor(min_turn_radius, drivatar_turn_radius_curve)
		
	await get_tree().process_frame
	
	for waypoint in waypoints:
		waypoint.setup_collider_data(
			drivatar_max_waypoint_deviation_left,
			drivatar_max_waypoint_deviation_right
		)
		
func _add_drivatars():
	var start_index = 0
	for config in level.drivatars:
		var drivatar = _create_drivatar(config)
		var start_waypoint = waypoints[start_index]
		drivatar_container.add_child(drivatar)
		drivatars.append(drivatar)
		if !drivatar.is_node_ready():
			await drivatar.ready
		drivatar.waypoint_deviation_weight = 0.5 if start_index % 2 == 0 else -0.5
		drivatar.set_target_waypoint(start_waypoint)
		if level.drivatars.size() == 1:
			drivatar.global_position = Vector2(
				start_position.x,
				start_waypoint.get_adjusted_target_position(drivatar.waypoint_deviation_weight).y
			)
		else:
			drivatar.global_position = round(start_waypoint.get_adjusted_target_position(drivatar.waypoint_deviation_weight))
		start_index += 1
	
func _create_drivatar(config: DrivatarConfig) -> Drivatar:
	var drivatar = DRIVATAR_SCENE.instantiate() as Drivatar
	drivatar.config = config
	return drivatar

func _create_waypoint() -> RoadWaypoint:
	var waypoint = WAYPOINT_SCENE.instantiate() as RoadWaypoint
	waypoint.global_position = ideal_path_follow.global_position
	waypoint.rotation_degrees = ideal_path_follow.global_rotation_degrees + 90
	return waypoint
	
func _create_road(slot: RoadSlot, index: int) -> Road:
	var road = slot.scene.instantiate() as Road
	road.finished.connect(_on_road_finished.bind(index))
	return road
	
func _create_ideal_path() -> Curve2D:
	var result = Curve2D.new()
	for road in roads:
		var road_path: Path2D = road.ideal_path
		var road_curve: Curve2D = road_path.curve
		
		for point_index in road_curve.point_count:
			var point_position = road_curve.get_point_position(point_index)
			var point_in = road_curve.get_point_in(point_index)
			var point_out = road_curve.get_point_out(point_index)
			var local_position = ideal_path.to_local(road_path.to_global(point_position))
			
			result.add_point(
				local_position,
				ideal_path.to_local(road_path.to_global(point_position + point_in)) - local_position,
				ideal_path.to_local(road_path.to_global(point_position + point_out)) - local_position
			)
	return result

func _on_road_finished(index: int):
	if index >= roads.size() - 1:
		is_finished = true
		finished.emit(roads[index])
		
	if index + SIGN_LOOK_AHEAD_END_OFFSET == sign_road_index:
		sign_road_index = -1
		sign_ended.emit()
		return
		
	var target_index = index + SIGN_LOOK_AHEAD_START_OFFSET
	if target_index < road_slots.size():
		var target_slot = road_slots[target_index]
		if target_slot.sign != null:
			sign_road_index = index + SIGN_LOOK_AHEAD_START_OFFSET
			sign_started.emit(target_slot.sign, target_slot.sign_background, target_slot.direction)
