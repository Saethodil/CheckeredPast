extends Node

class_name GameCreditsTrackManager

@export var straight_slot: RoadSlot
@export var curve_slots: Array[RoadSlot]
@export var road_container: Node2D

var roads: Array[Road] = []
var finished_road_index = ROAD_PRELOAD_AMOUNT - 1
var straight_count = 0

const SIGN_LOOK_AHEAD_START_OFFSET = 3
const SIGN_LOOK_AHEAD_END_OFFSET = 1

var start_position: Vector2:
	get():
		if roads.is_empty(): return Vector2.ZERO
		
		var entrance_marker = roads[ROAD_PRELOAD_AMOUNT].entrance_marker
		return Vector2(
			entrance_marker.global_position.x + START_POSITION_OFFSET,
			entrance_marker.global_position.x + 10
		)

const ROAD_PRELOAD_AMOUNT = 3
const ROAD_MAX_AMOUNT = 8
const START_POSITION_OFFSET = 5
	
func setup():
	await _fill_straights()
	
func _fill_straights():
	for placeholder_index in range(ROAD_PRELOAD_AMOUNT):
		await _append_placeholder_road(straight_slot)
	for road_slot_index in range(ROAD_MAX_AMOUNT - ROAD_PRELOAD_AMOUNT):
		await _append_road(straight_slot)
	straight_count = ROAD_MAX_AMOUNT
	
func _append_placeholder_road(slot: RoadSlot):
	var road = _create_road(slot) as Road
	
	road.hide()
	road_container.add_child(road)
	if !road.is_node_ready():
		await road.ready
	road.global_position -= road.exit_marker.position
	roads.append(road)

func _append_road(slot: RoadSlot):
	var road = _create_road(slot) as Road
	
	# Put road off-screen initially to avoid it from appearing briefly
	road.global_position = Vector2.ZERO if roads.is_empty() else roads[-1].exit_marker.global_position
	
	road_container.add_child(road)
	if !road.is_node_ready():
		await road.ready

	road.global_position -= road.entrance_marker.position
	roads.append(road)
	if roads.size() > ROAD_MAX_AMOUNT:
		var old_road = roads[0]
		roads.remove_at(0)
		old_road.queue_free()

func _create_road(slot: RoadSlot) -> Road:
	var road = slot.scene.instantiate() as Road
	road.finished.connect(_on_road_finished.bind(slot))
	return road
	
func _on_road_finished(slot: RoadSlot):
	finished_road_index += 1
	
	call_deferred("_append_road", straight_slot)
	straight_count += 1
