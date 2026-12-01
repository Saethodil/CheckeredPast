class_name GamePause
extends CanvasLayer

signal resume_requested
signal menu_requested
signal restart_requested

@onready var resume_button: Button = %ResumeButton
@onready var restart_button: Button = %RestartButton

var is_race_scene: bool = false

func _unhandled_input(_event: InputEvent):
	if _event.is_action_pressed("pause"):
		resume_requested.emit()
		get_viewport().set_input_as_handled()
		

func _ready():
	if is_race_scene:
		restart_button.visible = true
		restart_button.grab_focus()
	else:
		resume_button.grab_focus()

func _on_resume_button_pressed():
	resume_requested.emit()

func _on_menu_button_pressed():
	menu_requested.emit()

func _on_restart_button_pressed() -> void:
	restart_requested.emit()
