extends Node2D

class_name GameCredits

signal finished

@onready var track_manager: GameCreditsTrackManager = $TrackManager
@onready var player: Player = $Player
@onready var credits_label: RichTextLabel = %CreditsLabel
@onready var credits_panel: PanelContainer = %CreditsPanel
@onready var leaves: Leaves = $VFX/Leaves
@onready var camera: RaceCamera = $Camera2D

var hint_index = -1
var progress_tween: Tween

const CREDITS_ENTRANCE_DELAY = 1.0
const CREDITS_INTERITEM_ENTRANCE_DELAY = 0.5

const CREDITS_SEQUENCE_TIME = 20.0

func _ready():
	await track_manager.setup()
	leaves.enabled = true
	player.global_position = track_manager.start_position
	player.min_limit_position = camera.limit_top
	player.max_limit_position = camera.limit_bottom
	player.state = Player.State.DRIVING
	
	await player.shift_reached
	
	await get_tree().create_timer(CREDITS_ENTRANCE_DELAY).timeout
	
	var credits_tween = create_tween()
	credits_tween.tween_property(credits_panel, "modulate", Color.WHITE, CREDITS_INTERITEM_ENTRANCE_DELAY)
	credits_tween.tween_property(credits_label, "position:y", -1*credits_label.size.y - 30, CREDITS_SEQUENCE_TIME)
	credits_tween.tween_property(credits_panel, "modulate", Color.TRANSPARENT, CREDITS_INTERITEM_ENTRANCE_DELAY)

	await credits_tween.finished
	
	finished.emit()
	
func _physics_process(_delta: float):
	var current_speed = player.current_speed_kmh
	leaves.speed = int(current_speed)
