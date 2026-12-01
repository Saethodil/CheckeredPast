extends Node2D

class_name Tutorial

signal finished
signal dialogue_advanced
signal practice_finished

@onready var hud: Hud = $Hud
@onready var track_manager: TutorialTrackManager = $TrackManager
@onready var player: Player = $Player
@onready var sfx_sign_up: AudioStreamPlayer = $SFX/SignUp
@onready var sfx_sign_down: AudioStreamPlayer = $SFX/SignDown
@onready var sfx_hint: AudioStreamPlayer = $SFX/Hint
@onready var accelerate_input_hint: Node2D = $Player/Inputs/Accelerate
@onready var accelerate_input_shift: Node2D = $Player/Inputs/Shift
@onready var camera: RaceCamera = $Camera2D

var hints: Array[String] = [
	"Welcome to the track!",
	"Your goal: get to the checkered flag first.",
	"I'll let you know how close it is...",
	"...and warn you when turns approach.",
	"Accelerate to warm up your engine.",
	"Watch the lights, and keep your foot on the gas!",
	"Once you find the sweet spot, [color=#94ad39]shift[/color] to the next gear!",
	"That's it!",
	"Keep practicing. When you've got it, let me know. (ENTER)"
]

var hint_emotions: Dictionary[int, HudHint.Emotion] = {
	0: HudHint.Emotion.THRILLED,
	1: HudHint.Emotion.CONCERNED,
	3: HudHint.Emotion.CONCERNED,
	5: HudHint.Emotion.CONCERNED,
	7: HudHint.Emotion.THRILLED
}
var hint_index = -1
var progress_tween: Tween

const EXAMPLE_SIGN_TEXTURE = preload("res://assets/sprites/signs/sign_curve_up_2.png")
const EXAMPLE_SIGN_TEXTURE_BACKGROUND = preload("res://assets/sprites/signs/sign.png")
const HINT_ENTRANCE_DELAY = 1.0
const HINT_INTERITEM_ENTRANCE_DELAY = 0.5

func _ready():
	player.is_throttle_allowed = false
	player.min_limit_position = camera.limit_top
	player.max_limit_position = camera.limit_bottom - hud.hint.content_container.size.y - 20
	hud.standings.placement = 1
	hud.progress.is_indicator_visible = true
	BackgroundMusicPlayer.play_background(BackgroundMusicPlayer.BackgroundTrack.TRAINING)
	await track_manager.setup()
	player.global_position = track_manager.start_position
	await get_tree().create_timer(HINT_ENTRANCE_DELAY).timeout
	await hud.hint.appear()
	
	_show_next_hint(false)
	await dialogue_advanced
	
	await hud.hint.hide_text()
	_show_next_hint(false)
	hud.standings.is_indicator_visible = true
	await dialogue_advanced
	hud.standings.is_indicator_visible = false
	
	await hud.hint.hide_text()
	_show_next_hint(false)
	_show_progress()
	await dialogue_advanced
	progress_tween.kill()
	hud.progress.reset()
	
	await hud.hint.hide_text()
	_show_next_hint()
	hud.sign.appear(EXAMPLE_SIGN_TEXTURE, EXAMPLE_SIGN_TEXTURE_BACKGROUND)
	sfx_sign_up.play()
	await dialogue_advanced
	
	hud.sign.disappear()
	await hud.hint.hide_text()
	hud.hint.next_container.hide()
	player.is_throttle_allowed = true
	accelerate_input_hint.show()
	_show_next_hint(false)
	await player.shift_reached
	
	await hud.hint.hide_text()
	accelerate_input_hint.hide()
	_show_next_hint()
	await hud.countdown.start()
	
	player.state = Player.State.DRIVING
	await hud.hint.hide_text()
	await get_tree().create_timer(1.0).timeout
	accelerate_input_shift.show()
	_show_next_hint(false)
	
	var is_perfect: bool = false
	while !is_perfect:
		var shift_params = await player.gear_shifted
		is_perfect = shift_params[1]
	accelerate_input_shift.hide()
	await _show_next_hint()
	
	await get_tree().create_timer(5.0).timeout
	await _show_next_hint()
	await practice_finished
	
	finished.emit()
	
func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("hint_advance"):
		dialogue_advanced.emit()
	elif event.is_action_pressed("tutorial_finish"):
		practice_finished.emit()
		
func _show_progress():
	progress_tween = create_tween()
	progress_tween.set_loops()
	for index in range(4):
		progress_tween.tween_callback(func():
			hud.progress.value = (index + 1) * 0.15
		).set_delay(0.25)
	progress_tween.tween_callback(func(): hud.progress.reset()).set_delay(0.5)
	
func _show_next_hint(include_hide: bool = true):
	hint_index += 1
	if include_hide:
		await hud.hint.hide_text()
		await get_tree().create_timer(HINT_INTERITEM_ENTRANCE_DELAY).timeout
	await hud.hint.show_text(hints[hint_index], _get_hint_emotion(hint_index))

func _get_hint_emotion(index: int) -> HudHint.Emotion:
	return hint_emotions.get(index, HudHint.Emotion.STANDARD) 
	
func _on_track_manager_sign_ended() -> void:
	hud.sign.disappear()

func _on_track_manager_sign_started(texture: Texture2D, background: Texture2D, direction: Vector2) -> void:
	var stream_player: AudioStreamPlayer
	if direction == Vector2.UP:
		stream_player = sfx_sign_up
	elif direction == Vector2.DOWN:
		stream_player = sfx_sign_down

	hud.sign.appear(texture, background)
	stream_player.play()
