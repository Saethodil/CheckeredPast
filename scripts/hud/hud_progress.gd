extends PanelContainer

class_name HudProgress

@onready var label: Label = $MarginContainer/HBoxContainer/ValueLabel

var tween: Tween

const TWEEN_DURATION = 0.5

# Number in range [0, 1]
var _progress: float = 0
var progress: float:
	get():
		return _progress
	set(value):
		if is_node_ready():
			_update_text_with_animation(_progress, value)
		_progress = value
			
func _ready():
	_update_text(_progress)
	
func _update_text_with_animation(old_value: float, new_value: float):
	if tween:
		tween.kill()
	tween = create_tween()
	tween.tween_method(_update_text, old_value, new_value, TWEEN_DURATION)
	
func _update_text(value: float):
	label.text = str(int(floor(value * 100))) + "%"
