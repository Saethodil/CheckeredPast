extends MarginContainer

class_name HudProgressBar

@onready var progress_bar: TextureProgressBar = $TextureProgressBar
@onready var strip_rect: TextureRect = $TextureProgressBar/StripRect
@onready var indicator_container: Control = $TextureProgressBar/MarginContainer

const CHANGE_DURATION = 0.25

var _is_indicator_visible: bool = false
var is_indicator_visible: bool:
	get():
		return _is_indicator_visible
	set(new_value):
		_is_indicator_visible = new_value
		if is_node_ready():
			_update_indicator_visibility(value)

var _value: float = 0.0
var value: float:
	get():
		return _value
	set(new_value):
		_value = new_value
		if is_node_ready():
			_on_value_changed()

var progress_tween: Tween = null

var is_animating: bool:
	get():
		return progress_tween && progress_tween.is_running()
		
func _ready():
	reset()
	
func reset():
	_value = 0.0
	if progress_tween:
		progress_tween.kill()
		progress_tween = null
	_update_display_value(0.0)
	
func _update_indicator_visibility(display_value: float):
	indicator_container.visible = is_indicator_visible && display_value > 0
	
func _on_value_changed():
	if progress_tween:
		progress_tween.kill()
		progress_tween = null

	progress_tween = create_tween()
	progress_tween.tween_method(
		_update_display_value,
		progress_bar.value,
		value,
		CHANGE_DURATION
	)
	
func _update_display_value(display_value: float):
	progress_bar.value = display_value
	indicator_container.position.x = progress_bar.size.x * display_value * 0.5 - (indicator_container.size.x * 0.5)
	strip_rect.position.x = progress_bar.size.x * display_value
	strip_rect.visible = display_value > 0 && display_value < 1
	_update_indicator_visibility(display_value)
