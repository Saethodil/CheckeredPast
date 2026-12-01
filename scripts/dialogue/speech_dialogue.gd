class_name SpeechDialogue

extends MarginContainer

@onready var speech_container: Control = %SpeechContainer
@onready var letter_display_timer = $LetterDisplayTimer

signal dialogue_finished
signal sound_requested

const SPEECH_SCENE = preload("res://scenes/dialogue/speech.tscn")

const LETTER_PUNCTUATION_TIME = 0.2
const LETTER_SPACE_TIME = 0.03
const LETTER_DEFAULT_TIME = 0.01

var text_panel: Panel
var name_panel: Panel
var text_container: VBoxContainer
var text_label: RichTextLabel
var name_label: Label
var next_indicator: MarginContainer
var avatar: TextureRect
var avatar_panel: ColorRect
var text_letter_position = 0
var next_text_index = 0
var text_entries: Array = []

var current_speech: Speech

var current_text_without_tags: String:
	get():
		var regex = RegEx.new()
		regex.compile("\\[.*?\\]")
		return regex.sub(text_label.text, "", true)

var _is_last_text: bool
var is_last_text: bool:
	get():
		#return next_text_index == text_entries.size()
		return _is_last_text
	set(value):
		_is_last_text = value
		
var is_positioning_text: bool:
	get():
		return text_label.visible_ratio < 1
		
func _ready() -> void:
	queue_redraw()
	_setup_new_dialogue()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dialogue_advance"):
		if is_positioning_text:
			_skip_text_positioning()
		else:
			_show_next_text()
		event.get_rid()

# Set up the first message in the dialog sequence
func _setup_new_dialogue() -> void:
	current_speech = SPEECH_SCENE.instantiate() as Speech
	speech_container.add_child(current_speech)

	text_panel = current_speech.text_panel
	name_panel = current_speech.name_panel
	text_container = current_speech.text_container
	text_label = current_speech.text_label
	next_indicator = current_speech.next_indicator
	
	
	name_label = current_speech.name_label
	avatar = current_speech.avatar
	avatar_panel = current_speech.avatar_panel

# Used to initiate the dialog sequence and show the text
func play_dialogue() -> void:
	_show_next_text()

func _show_next_text():
	if next_text_index >= text_entries.size():
		dialogue_finished.emit()
	else:
		next_text_index += 1
		_show_text(text_entries[next_text_index - 1])

# Show animation of current message
func _show_text(text: String) -> void:
	text_letter_position = 0
	text_label.text = text
	if text.is_empty():
		_on_text_showed()
	else:
		_increase_letter_position()

func _increase_letter_position():
	var text = current_text_without_tags
	text_label.visible_characters = text_letter_position + 1
	
	match text[text_letter_position]:
		"!", ".", ",", "?", "-", " ":
			_play_sound()
	
	if text_letter_position + 1 >= text.length():
		_on_text_showed()
		return
		
	var letter_display_time: float
	match text[text_letter_position]:
		"!", ".", ",", "?", "-":
			letter_display_time = LETTER_PUNCTUATION_TIME
		" ":
			letter_display_time = LETTER_SPACE_TIME
		_:
			letter_display_time = LETTER_DEFAULT_TIME
			
	letter_display_timer.wait_time = letter_display_time
	letter_display_timer.start()
	text_letter_position += 1

func _on_letter_display_timeout():
	_increase_letter_position()

func _skip_text_positioning():
	text_label.visible_characters = current_text_without_tags.length()
	letter_display_timer.stop()
	_on_text_showed()

# Used to end the dialog sequence and hide the message
func hide_text() -> void:
	await _hide_message(self, Vector2(0, -1 * self.size.y))

# Hide animation of current message
func _hide_message(object: Object, end_position: Vector2) -> void:
	var tween = create_tween()
	tween.set_ease(Tween.EASE_IN)
	tween.tween_property(object, "position", end_position, 0.25)
	tween.parallel().tween_property(object, "modulate", Color.TRANSPARENT, 0.25)
	tween.play()
	
	await tween.finished

func show_indicator() -> void:
	current_speech.show_indicator()

func _on_text_showed():
	_show_next_indicator_if_needed()

func _show_next_indicator_if_needed():
	if  !is_last_text:
		next_indicator.show()

func _play_sound():
	sound_requested.emit()
