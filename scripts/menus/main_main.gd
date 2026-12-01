extends Node2D
class_name MainMenu

signal continue_requested
signal play_requested
signal credits_requested
signal settings_requested

@onready var credits_button = %CreditsButton
@onready var play_button = %PlayButton
@onready var settings_button = %SettingsButton
@onready var continue_button = %ContinueButton

var is_navigating: bool = false

var selected_index = 1
var buttons = []

const SCROLL_TIME = 0.3
const SCROLL_DISTANCE = 320

func _ready() -> void:
	BackgroundMusicPlayer.play_background(BackgroundMusicPlayer.BackgroundTrack.MENU)
	buttons = [credits_button, play_button, settings_button]
	play_button.grab_focus()
	
	if GameState.has_data_value(GameState.DATA_KEY_SEGMENT_INDEX):
		continue_button.visible = true
		continue_button.grab_focus()

func _on_play_button_pressed() -> void:
	if !is_navigating:
		is_navigating = true
		play_requested.emit()

func _on_settings_button_pressed() -> void:
	if !is_navigating:
		is_navigating = true
		settings_requested.emit()

func _on_credits_button_pressed() -> void:
	if !is_navigating:
		is_navigating = true
		credits_requested.emit()

func _on_continue_button_pressed() -> void:
	if !is_navigating:
		is_navigating = true
		continue_requested.emit()
