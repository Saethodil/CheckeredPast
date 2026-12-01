extends Control

class_name HudHint

enum Emotion {
	STANDARD,
	THRILLED,
	CONCERNED
}
		
@onready var container: Control = $PanelContainer
@onready var content_container: MarginContainer = $%ContentContainer
@onready var next_container: Control = %NextContainer
@onready var text_label: RichTextLabel = %TextLabel
@onready var fender_texture_rect: TextureRect = %FenderTexture

const ENTRANCE_DURATION = 0.5
const TEXT_ENTRANCE_DURATION = 0.5
const TEXT_EXIT_DURATION = 0.5
const NEXT_INDICATOR_ENTRANCE_DELAY = 0.3
const ZOOM_FACTOR = 2.0
const FENDER_STANDARD = preload("res://assets/dialogue/speakers/Fender-standard.png")
const FENDER_CONCERNED = preload("res://assets/dialogue/speakers/Fender-concerned.png")
const FENDER_THRILLED = preload("res://assets/dialogue/speakers/Fender-thrilled.png")

func _ready():
	hide_text(false)

func appear():
	var tween = create_tween()
	
	container.position.y = get_viewport_rect().size.y / ZOOM_FACTOR
	
	show()
	
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(
		container, 
		"position:y", 
		container.position.y - container.size.y, 
		ENTRANCE_DURATION
	)
	
	await tween.finished

func disappear():
	var tween = create_tween()
	
	tween.set_ease(Tween.EASE_IN)
	tween.set_trans(Tween.TRANS_BOUNCE)
	tween.tween_property(
		container,
		"position:y",
		container.position.y + container.size.y,
		ENTRANCE_DURATION
	)
	tween.play()
	await tween.finished
	
	hide()
	
func show_text(text: String, emotion: Emotion = Emotion.STANDARD):
	content_container.modulate.a = 0
	text_label.text = text
	
	var tween = create_tween()
	
	tween.set_parallel()
	tween.tween_property(
		content_container, 
		"modulate:a",
		1,
		TEXT_ENTRANCE_DURATION
	)
	
	var emotion_texture = _get_emotion_texture(emotion)
	if fender_texture_rect.texture != emotion_texture:
		tween.tween_callback(func(): fender_texture_rect.texture = emotion_texture).set_delay(TEXT_ENTRANCE_DURATION / 2.0)
	
	await tween.finished
	
func hide_text(animated: bool = true):
	if !animated:
		content_container.modulate.a = 0
		return
		
	var tween = create_tween()
	
	tween.tween_property(
		content_container, 
		"modulate:a",
		0,
		TEXT_EXIT_DURATION
	)
	
	await tween.finished
	
func _get_emotion_texture(emotion: Emotion) -> Texture2D:
	match emotion:
		Emotion.THRILLED:
			return FENDER_THRILLED
		Emotion.CONCERNED:
			return FENDER_CONCERNED
		_:
			return FENDER_STANDARD
