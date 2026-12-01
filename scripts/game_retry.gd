class_name GameRetry
extends CanvasLayer

signal menu_requested
signal retry_requested

@export var placement: int = 0

@onready var retry_button: Button = %RetryButton
@onready var title_label: Label = %TitleLabel

var title_text: String:
	get():
		match placement:
			2: 
				return "So close!"
			3:
				return "Maybe next time?"
			_:
				return "Keep at it!"

func _ready():
	title_label.text = title_text
	retry_button.grab_focus()

func _on_menu_button_pressed() -> void:
	menu_requested.emit()

func _on_retry_button_pressed() -> void:
	retry_requested.emit()
