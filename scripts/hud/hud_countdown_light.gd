extends MarginContainer

class_name HudCountdownLight

enum State {
	OFF,
	ON
}

@onready var off_texture: TextureRect = $Off
@onready var on_texture: TextureRect = $On

const APPEARANCE_DURATION = 0.3

var _state: State = State.OFF
var state: State:
	get():
		return _state
	set(value):
		_state = value
		if is_node_ready():
			_update_appearance()

func _ready():
	_update_appearance()
	
func _update_appearance():
	match state:
		State.ON:
			var tween = create_tween()
			tween.tween_property(on_texture, "modulate:a", 1, APPEARANCE_DURATION)
		State.OFF:
			on_texture.modulate.a = 0
