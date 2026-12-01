extends Node2D

class_name GameManager

signal menu_requested

var pause_previous_focus_owner: Control

@onready var game_container = $GameContainer

const TUTORIAL_SCENE = preload("res://scenes/tutorial.tscn")
const RACE_SCENE = preload("res://scenes/race.tscn")
const DIALOGUE_SCENE = preload("res://scenes/dialogue/dialogue_main.tscn")
const GAME_SEGMENTS = preload("res://scenes/game_segments.tres")
const GAME_PAUSE_SCENE = preload("res://scenes/game_pause.tscn")
const GAME_RETRY_SCENE = preload("res://scenes/game_retry.tscn")
const GAME_CREDITS_SCENE = preload("res://scenes/game_credits.tscn")
const GAME_END_SCENE = preload("res://scenes/game_end.tscn")
const GAME_SEGMENT_TRANSITION_DELAY = 1.0

var segment_index = -1
var has_won = false

var current_scene: Node
var current_segment: GameSegment

func _ready():
	_show_next_scene()

func _unhandled_input(_event: InputEvent):
	if Input.is_action_just_pressed("pause") && !has_won:
		_on_game_pause_requested()
		get_viewport().set_input_as_handled()	

func _on_game_pause_requested():
	_save_previous_focus_if_needed()
	get_tree().paused = true
	var game_pause_layer = GAME_PAUSE_SCENE.instantiate() as GamePause
	game_pause_layer.resume_requested.connect(_on_game_resume_requested.bind(game_pause_layer))
	game_pause_layer.menu_requested.connect(_on_game_menu_requested.bind(game_pause_layer))
	game_pause_layer.restart_requested.connect(_on_game_pause_restart_requested.bind(game_pause_layer))
	game_pause_layer.is_race_scene = current_segment.type == GameSegment.Type.RACE
	add_child(game_pause_layer)	
	
func _on_game_resume_requested(game_pause_layer: Node):
	get_tree().paused = false
	game_pause_layer.queue_free()
	_restore_previous_focus_if_needed()
	
func _on_game_menu_requested(game_pause_layer: Node):
	#Save segment_index
	GameState.set_data_value(GameState.DATA_KEY_SEGMENT_INDEX, segment_index-1)
	
	get_tree().paused = false
	game_pause_layer.queue_free()
	game_container.queue_free()
	current_segment = null
	menu_requested.emit()
	
func _on_game_pause_restart_requested(game_pause_layer: Node):
	BackgroundMusicPlayer.stop()
	await FadeTransition.fade_out_in(func():
		get_tree().paused = false
		game_pause_layer.queue_free()
		if current_scene:
			current_scene.queue_free()
		_restore_previous_focus_if_needed()
		await _show_scene(_create_scene(GAME_SEGMENTS.segments[segment_index]))
	)
	
func _on_game_retry_retry_requested(retry: GameRetry):
	await FadeTransition.fade_out_in(func():
		retry.queue_free()	
		await _show_scene(_create_scene(GAME_SEGMENTS.segments[segment_index]))
	)

func _save_previous_focus_if_needed():
	pause_previous_focus_owner = get_viewport().gui_get_focus_owner()
	
func _restore_previous_focus_if_needed():
	if pause_previous_focus_owner:
		pause_previous_focus_owner.grab_focus()
		pause_previous_focus_owner = null
	
func _show_next_scene():
	segment_index += 1
	if segment_index < GAME_SEGMENTS.segments.size():
		await BackgroundMusicPlayer.stop_background(GAME_SEGMENT_TRANSITION_DELAY)
		await _show_scene(_create_scene(GAME_SEGMENTS.segments[segment_index]))
	else:
		has_won = true
		await _show_scene(_create_game_credits())
	
func _show_scene(scene: Node):
	current_scene = scene
	game_container.add_child(scene)
	if scene && !scene.is_node_ready():
		await scene.ready
	
func _create_scene(segment: GameSegment) -> Node:
	current_segment = segment
	match segment.type:
		GameSegment.Type.CUTSCENE:
			return _create_cutscene(segment.cutscene_index)
		GameSegment.Type.RACE:
			return _create_race(segment.race_level)
		GameSegment.Type.TUTORIAL:
			return _create_tutorial()
		_:
			return null

func _create_cutscene(index: int) -> Node:
	var cutscene = DIALOGUE_SCENE.instantiate() as DialogueMain
	cutscene.scene_finished.connect(_on_segment_finished.bind(cutscene))
	cutscene.scene_number = index
	return cutscene
	
func _create_retry(placement: int) -> Node:
	var retry = GAME_RETRY_SCENE.instantiate() as GameRetry
	retry.placement = placement
	retry.menu_requested.connect(_on_game_menu_requested.bind(retry))
	retry.retry_requested.connect(_on_game_retry_retry_requested.bind(retry))
	return retry
	
func _create_race(level: Level) -> Node:
	var race = RACE_SCENE.instantiate() as Race
	race.level = level
	race.finished.connect(_on_segment_finished.bind(race))
	race.lost.connect(_on_race_lost.bind(race))
	return race
	
func _create_game_credits() -> Node:
	var game_credits = GAME_CREDITS_SCENE.instantiate() as GameCredits
	game_credits.finished.connect(_on_credits_finished.bind(game_credits))
	return game_credits
	
func _create_end() -> Node:
	var end = GAME_END_SCENE.instantiate()
	return end
	
func _create_tutorial() -> Node2D:
	var tutorial = TUTORIAL_SCENE.instantiate() as Tutorial
	tutorial.finished.connect(_on_segment_finished.bind(tutorial))
	return tutorial
	
func _on_race_lost(placement: int, race: Race):
	await FadeTransition.fade_out_in(func():
		race.queue_free()
		await _show_scene(_create_retry(placement))
	)
	
func _on_segment_finished(scene: Node2D):
	await FadeTransition.fade_out_in(func():
		scene.queue_free()	
		await _show_next_scene()
	)

func _on_credits_finished(scene: Node2D):
	await FadeTransition.fade_out_in(func():
		scene.queue_free()
		await _show_scene(_create_end())
	)
