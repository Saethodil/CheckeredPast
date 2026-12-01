extends Node2D

class_name DialogueMain

signal scene_finished

@onready var background: TextureRect = $Background
@onready var background_blurred: TextureRect = $BackgroundBlurred
@onready var leaves: Leaves = $Leaves
@onready var snow: Snow = $Snow
@onready var dialogue_layer: CanvasLayer = $DialogueLayer

const DIALOGUE_DATA_PATH = "res://assets/dialogue/story_sequences_%s.json"
const DIALOGUE_SCENE = preload("res://scenes/dialogue/dialogue.tscn")
const RENDER_LAYER = 10
const DIALOGUE_KEY = "dialogue"

const LOCATION_KEY = "location"
const WEATHER_KEY = "weather"
const MUSIC_KEY = "music"

const BACKGROUND_PATH = "res://assets/dialogue/%s-%s.png"

# Set scene_data from wherever dialogue main scene is being instantiated
# scene_data should encompass all information in given scene json file

#TODO: REMOVE (_scene_number) PLACEHOLDER FOR TESTING
var _scene_number: int = 6
var scene_number: int:
	get(): 
		return _scene_number
	set(value):
		_scene_number = value

var scene_data: Dictionary

var dialogue_data: Array:
	get():
		if !scene_data.has(DIALOGUE_KEY):
			return [""]
			
		var raw_data = scene_data[DIALOGUE_KEY]
		if raw_data is String:
			return [raw_data]
		else:
			return raw_data

var current_dialogue_index: int = 0

var current_dialogue: Dictionary:
	get():
		if dialogue_data == [""]:
			return {}
		else:
			return dialogue_data[current_dialogue_index]

func _ready() -> void:
	load_scene_data(DIALOGUE_DATA_PATH % scene_number)
	_prepare_scene()
	play_scene()

func _prepare_scene() -> void:
	var location = scene_data[LOCATION_KEY]
	var weather = scene_data[WEATHER_KEY]
	
	if scene_data.has(MUSIC_KEY):
		BackgroundMusicPlayer.play_background_by_name(scene_data[MUSIC_KEY])
	
	var background_texture = load(BACKGROUND_PATH % [location, weather])
	background.texture = background_texture
	
	if weather == "winter":
		snow.enabled = true
	elif weather == "autumn":
		leaves.enabled = true
	
	var blurred_image = Image.new()
	blurred_image.copy_from(background_texture.get_image())
	blurred_image.resize(64, 56, Image.INTERPOLATE_LANCZOS)
	blurred_image.resize(640, 560, Image.INTERPOLATE_LANCZOS)
	
	background_blurred.texture = ImageTexture.create_from_image(blurred_image)


func load_scene_data(resource_path: String) -> void:
	var file = FileAccess.open(resource_path, FileAccess.READ)
	scene_data = JSON.parse_string(file.get_as_text())
	
# Called once for the entire scene
func play_scene():
	if current_dialogue["type"] != "interlude":
		await play_intro()
		
	show_next_dialogue()

func show_next_dialogue():
	var new_dialogue = DIALOGUE_SCENE.instantiate() as Dialogue
	new_dialogue.current_dialogue = current_dialogue
	new_dialogue.finished.connect(_on_dialogue_finished)
	if current_dialogue.type == "speech":
		await blur()
	dialogue_layer.add_child(new_dialogue)

var is_showing_dialog: bool:
	get():
		return get_child_count() > 0

func play_intro():
	await FadeTransition.fade_in()
	
	var distance = get_viewport_rect().size.y - 560
	var bg_tween = create_tween()
	bg_tween.tween_property(background, "position", Vector2(background.position.x, distance), 1)
	bg_tween.play()
	await bg_tween.finished

func _on_dialogue_finished():
	if current_dialogue["type"] == "interlude":
		await play_intro()

	current_dialogue_index += 1
	if current_dialogue_index < dialogue_data.size():
		await unblur()
		show_next_dialogue()
	else:
		end_scene()
		
func end_scene():
	await FadeTransition.fade_out()
	
	scene_finished.emit()
	
func blur() -> void:
	var blur_tween = create_tween()
	blur_tween.tween_property(background_blurred, "modulate", Color.WHITE, 0.3)
	blur_tween.play()
	await blur_tween.finished

func unblur() -> void:
	var blur_tween = create_tween()
	blur_tween.tween_property(background_blurred, "modulate", Color.TRANSPARENT, 0.3)
	blur_tween.play()
	await blur_tween.finished
