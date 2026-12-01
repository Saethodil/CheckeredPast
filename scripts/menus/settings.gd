extends CanvasLayer
class_name Settings

signal back_pressed

@onready var back_button = %BackButton
@onready var sfx_volume_change_sound_player = $SFXVolumeChangeSoundPlayer
@onready var dialogue_volume_change_sound_player = $DialogueVolumeChangeSoundPlayer
@onready var music_volume_slider = %MusicVolumeSlider
@onready var sfx_volume_slider = %SFXVolumeSlider
@onready var dialogue_volume_slider = %DialogueVolumeSlider

var music_drag:bool = false
var sfx_drag:bool = false
var dialogue_drag:bool = false

func _ready():
	back_button.grab_focus()
	sfx_volume_slider.value_changed.connect(_on_sfx_volume_slider_value_changed)
	dialogue_volume_slider.value_changed.connect(_on_dialogue_volume_slider_value_changed)
	music_volume_slider.grab_focus()

func _on_back_button_pressed():
	back_pressed.emit()

func _on_sfx_volume_slider_value_changed(_value: float):
	sfx_volume_change_sound_player.play()

func _on_dialogue_volume_slider_value_changed(_value: float):
	dialogue_volume_change_sound_player.play()

func _on_music_volume_slider_drag_started() -> void:
	music_drag = true
	music_volume_slider.modulate = Color.LIGHT_GREEN
	
func _on_sfx_volume_slider_drag_started() -> void:
	sfx_drag = true
	sfx_volume_slider.modulate = Color.LIGHT_BLUE

func _on_dialogue_volume_slider_drag_started() -> void:
	dialogue_drag = true
	dialogue_volume_slider.modulate = Color.LIGHT_CORAL

func _on_music_volume_slider_drag_ended(value_changed: bool) -> void:
	music_drag = false
	music_volume_slider.modulate = Color.LIGHT_GREEN

func _on_sfx_volume_slider_drag_ended(value_changed: bool) -> void:
	sfx_drag = false
	sfx_volume_slider.modulate = Color.LIGHT_BLUE

func _on_dialogue_volume_slider_drag_ended(value_changed: bool) -> void:
	dialogue_drag = false
	dialogue_volume_slider.modulate = Color.LIGHT_CORAL

func _on_music_volume_slider_focus_entered() -> void:
	music_volume_slider.modulate = Color.LIGHT_GREEN
	
func _on_sfx_volume_slider_focus_entered() -> void:
	sfx_volume_slider.modulate = Color.LIGHT_BLUE

func _on_dialogue_volume_slider_focus_entered() -> void:
	dialogue_volume_slider.modulate = Color.LIGHT_CORAL

func _on_music_volume_slider_focus_exited() -> void:
	music_volume_slider.modulate = Color.WHITE
	
func _on_sfx_volume_slider_focus_exited() -> void:
	sfx_volume_slider.modulate = Color.WHITE

func _on_dialogue_volume_slider_focus_exited() -> void:
	dialogue_volume_slider.modulate = Color.WHITE

func _on_music_volume_slider_mouse_entered() -> void:
	music_volume_slider.modulate = Color.LIGHT_GREEN
	
func _on_sfx_volume_slider_mouse_entered() -> void:
	sfx_volume_slider.modulate = Color.WHITE

func _on_dialogue_volume_slider_mouse_entered() -> void:
	dialogue_volume_slider.modulate = Color.LIGHT_CORAL

func _on_music_volume_slider_mouse_exited() -> void:
	if !music_drag:
		music_volume_slider.modulate = Color.WHITE

func _on_sfx_volume_slider_mouse_exited() -> void:
	if !sfx_drag:
		sfx_volume_slider.modulate = Color.WHITE

func _on_dialogue_volume_slider_mouse_exited() -> void:
	if !dialogue_drag:
		dialogue_volume_slider.modulate = Color.WHITE
