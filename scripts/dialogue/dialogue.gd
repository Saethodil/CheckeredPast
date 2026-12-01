class_name Dialogue
extends MarginContainer

@onready var letter_display_timer = $LetterDisplayTimer
@onready var speech_audio_player = $SpeechAudioPlayer
@onready var dialogue_container = $DialogueContainer

#signal commands_requested(commands: Array)
signal finished(next_dialog_id: String)

var current_dialogue: Dictionary = {}
var next_dialogue_index = 0
var preferred_audio_player: AudioStreamPlayer
var text_label:RichTextLabel
var next_indicator: MarginContainer
var name_label: Label
var text_panel: Panel
var name_panel: Panel
var avatar: TextureRect
var avatar_panel: ColorRect
var dialogue
var pause_timer: Timer

const SPEAKER_RESOURCE_PATH = "res://assets/dialogue/speakers/%s.tres"
const SPEECH_DIALOGUE_SCENE = preload("res://scenes/dialogue/speech_dialogue.tscn")
const INTERLUDE_DIALOGUE_SCENE = preload("res://scenes/dialogue/interlude_dialogue.tscn")
const PAUSE_LENGTH = 0.75

enum DialogType {SPEECH, INTERLUDE, PAUSE}

const SPEAKER_KEY: String = "speaker"
const MUSIC_KEY: String = "music"
const MUSIC_NONE_VALUE: String = "none"

const TYPE_KEY: String = "type"
const SPEECH_TYPE_VALUE: String = "speech"
const INTERLUDE_TYPE_VALUE: String = "interlude"
const PAUSE_TYPE_VALUE: String = "pause"

# contains the text tracks of the current dialog/speaker
var text_entries: Array:
	get():
		if !current_dialogue.has("text"):
			return [""]
			
		var raw_data = current_dialogue["text"]
		if raw_data is String:
			return [raw_data]
		else:
			return raw_data
			
var has_speaker: bool:
	get():
		return current_dialogue.has("speaker")

# Tracks if the current dialog is a pause
var is_pause: bool:
	get():
		if pause_timer: 
			return !pause_timer.is_stopped() 
		else: 
			return false

var dialog_type: DialogType: 
	get():
		if !current_dialogue.has(TYPE_KEY):
			return DialogType.SPEECH
		
		var type = current_dialogue[TYPE_KEY]
		
		if type == SPEECH_TYPE_VALUE:
			return DialogType.SPEECH
		elif type == INTERLUDE_TYPE_VALUE:
			return DialogType.INTERLUDE
		else:
			return DialogType.PAUSE

func _ready():
	_setup_dialogue()
	
func _setup_dialogue():
	if dialog_type == DialogType.SPEECH: 
		dialogue = SPEECH_DIALOGUE_SCENE.instantiate() as SpeechDialogue
		dialogue.sound_requested.connect(_on_sound_requested)
	elif dialog_type == DialogType.INTERLUDE:
		dialogue = INTERLUDE_DIALOGUE_SCENE.instantiate() as InterludeDialogue
	elif dialog_type == DialogType.PAUSE:
		_play_music()
		pause_timer = Timer.new()
		pause_timer.one_shot = true
		pause_timer.wait_time = PAUSE_LENGTH
		pause_timer.timeout.connect(_on_dialogue_finished)
		add_child(pause_timer)
		pause_timer.start()
		await pause_timer.timeout
		return
		
	dialogue_container.add_child(dialogue)
	text_label = dialogue.text_label
	#next_indicator = dialogue.next_indicator
	name_label = dialogue.name_label
	text_panel = dialogue.text_panel
	name_panel = dialogue.name_panel
	avatar = dialogue.avatar
	avatar_panel = dialogue.avatar_panel
	dialogue.text_entries = text_entries
	dialogue.dialogue_finished.connect(_on_dialogue_finished)
	
	_show_character()
	_play_music()
	_play_dialogue()

func _show_character():
	var speaker
	if current_dialogue.has(SPEAKER_KEY):
		speaker = load(SPEAKER_RESOURCE_PATH % current_dialogue[SPEAKER_KEY]) as Speaker
		name_label.text = speaker.name
		
		var character_emotion_key: String = current_dialogue["emotion"]
		var character_emotion: SpeakerEmotion = speaker.emotions.get(character_emotion_key, speaker.emotions["standard"])
		avatar.texture = character_emotion.texture
		_setup_speech(speaker.sounds)
		
		var pc: Color = speaker.primary
		#var sc: Color = speaker.secondary

		var text_stylebox = StyleBoxFlat.new()
		text_stylebox.bg_color = Color8(52, 63, 65)
		text_stylebox.border_color = pc
		text_stylebox.border_width_bottom = 5
		text_stylebox.border_width_top = 5
		text_stylebox.border_width_left = 5
		text_stylebox.border_width_right = 5
		text_panel.add_theme_stylebox_override("panel", text_stylebox)

		var name_stylebox = StyleBoxFlat.new()
		name_stylebox.bg_color = pc
		name_stylebox.border_color = pc
		name_stylebox.border_width_bottom = 5
		name_stylebox.border_width_top = 5
		name_stylebox.border_width_left = 5
		name_stylebox.border_width_right = 5
		name_panel.add_theme_stylebox_override("panel", name_stylebox)
		
		avatar_panel.color = pc
		
func _play_music():
	if !current_dialogue.has(MUSIC_KEY): return
	
	var music = current_dialogue[MUSIC_KEY]
	if music == MUSIC_NONE_VALUE:
		BackgroundMusicPlayer.stop_background()
	else:
		BackgroundMusicPlayer.play_background_by_name(music)
		
func _setup_speech(streams: Array[AudioStream]):
	var randomizer = speech_audio_player.stream as AudioStreamRandomizer
	randomizer.streams_count = 0
	for stream in streams:
		randomizer.add_stream(0, stream)

func _play_dialogue():
	dialogue.play_dialogue()
							
func _on_dialogue_finished():
	#if dialogue:
		#await dialogue.hide_text()
	#	dialogue.hide_text()
	finished.emit()
	queue_free()
	
func _on_sound_requested():
	speech_audio_player.play()
