extends Node2D

class_name RoadWaypoint

@onready var right_collision: RayCast2D = $RightCollision
@onready var left_collision: RayCast2D = $LeftCollision
@onready var debug_label: Label = $DebugLabel

const MAX_TURN_RADIUS: float = 800
const COLLISION_MARGIN: float = 4

var index: int
var turn_radius: float
var turn_radius_factor: float
var previous_waypoint: RoadWaypoint
var next_waypoint: RoadWaypoint
var max_path_deviation_left: float
var max_path_deviation_right: float
var right_collision_distance: float
var right_collision_direction: Vector2
var left_collision_distance: float
var left_collision_direction: Vector2
	
func setup(previous: RoadWaypoint, next: RoadWaypoint, index_value: int):
	previous_waypoint = previous
	next_waypoint = next
	index = index_value
	debug_label.text = str(index)
	turn_radius = _calculate_turn_radius()
	
func setup_turn_radius_factor(min_turn_radius: float, curve: Curve):
	var adjusted_radius: float = clampf(turn_radius, min_turn_radius, MAX_TURN_RADIUS)
	var relative_radius_factor = (adjusted_radius - min_turn_radius) / (MAX_TURN_RADIUS - min_turn_radius)
	turn_radius_factor = curve.sample(relative_radius_factor)
	
func setup_collider_data(max_deviation_left: float, max_deviation_right: float):
	max_path_deviation_left = max_deviation_left
	max_path_deviation_right = max_deviation_right
	
	left_collision_direction = Vector2.LEFT.rotated(rotation)
	right_collision_direction = Vector2.RIGHT.rotated(rotation)
	
	if left_collision.is_colliding():
		left_collision_distance = max(0.0, global_position.distance_to(left_collision.get_collision_point()) - COLLISION_MARGIN)
	else:
		left_collision_distance = left_collision.target_position.length()
	
	if right_collision.is_colliding():
		right_collision_distance = max(0.0, global_position.distance_to(right_collision.get_collision_point()) - COLLISION_MARGIN)
	else:
		right_collision_distance = right_collision.target_position.length()
	
func _calculate_turn_radius() -> float:
	if !previous_waypoint || !next_waypoint: return MAX_TURN_RADIUS
	
	# https://artofproblemsolving.com/wiki/index.php/Circumradius#Formula_for_Circumradius
	var a: float = previous_waypoint.global_position.distance_to(global_position)
	var b: float = global_position.distance_to(next_waypoint.global_position)
	var c: float = next_waypoint.global_position.distance_to(previous_waypoint.global_position)
	var s: float = (a + b + c) / 2.0
	
	var area: float = sqrt(max(s * (s - a) * (s - b) * (s - c), 0.0))
	if !is_zero_approx(area):
		return (a * b * c) / (4.0 * area)
	
	return MAX_TURN_RADIUS
	
func get_adjusted_target_position(weight: float):
	if is_zero_approx(weight): return global_position
	
	if weight > 0.0:
		var deviation = weight * right_collision_distance
		deviation = clampf(deviation, -max_path_deviation_right, max_path_deviation_right)
		return right_collision_direction * deviation + global_position
	else:
		var deviation = weight * left_collision_distance
		deviation = clampf(deviation, -max_path_deviation_left, max_path_deviation_left)
		return global_position - left_collision_direction * deviation
	
func _to_string() -> String:
	return "%d next:%s previous: %s turn_radius: %.2f, turn_radius_factor: %.2f, left: %.2f, right: %.2f" % [
		index,
		"null" if !next_waypoint else str(next_waypoint.index),
		"null" if !previous_waypoint else str(previous_waypoint.index),
		turn_radius,
		turn_radius_factor,
		left_collision_distance,
		right_collision_distance
	]
 
