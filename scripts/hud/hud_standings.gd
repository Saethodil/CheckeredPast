extends PanelContainer

class_name HudStandings

@onready var label: Label = $MarginContainer/Label
@onready var next_indicator: Control = $MarginContainer/TutorialIndicator

var _is_indicator_visible = false
var is_indicator_visible: bool:
	get():
		return _is_indicator_visible
	set(value):
		_is_indicator_visible = value
		if is_node_ready():
			_update_indicator_visibility()

var _placement: int = 0
var placement: int:
	get():
		return _placement
	set(value):
		_placement = value
		if is_node_ready():
			_update_content()
			
var ordinal_placement: String:
	get():
		match placement:
			1:
				return "1st"
			2:
				return "2nd"
			3:
				return "3rd"
			_:
				return str(placement) + "th"
			
func _ready():
	_update_content()
	_update_indicator_visibility()
	
func _update_indicator_visibility():
	next_indicator.visible = is_indicator_visible
	
func _update_content():
	label.text = ordinal_placement
	label.label_settings.font_color = Color("e1a845") if placement == 1 else Color("e5efef")
