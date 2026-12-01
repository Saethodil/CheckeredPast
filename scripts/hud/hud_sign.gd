extends PanelContainer

class_name HudSign

@onready var foreground: TextureRect = $MarginContainer/Foreground
@onready var background: TextureRect = $MarginContainer/Background

var appearance_tween: Tween

const ENTRANCE_DURATION = 0.3
const EXIT_DURATION = 0.3

func _ready():
	disappear(false)
	
func appear(sign_texture: Texture2D, background_texture: Texture2D):
	if appearance_tween:
		appearance_tween.kill()
	
	modulate.a = 0
	foreground.texture = sign_texture
	background.texture = background_texture
		
	appearance_tween = create_tween()
	appearance_tween.tween_property(self, "modulate:a", 1.0, ENTRANCE_DURATION)

func disappear(animated: bool = true):
	if appearance_tween:
		appearance_tween.kill()
		
	if animated:
		appearance_tween = create_tween()
		appearance_tween.tween_property(self, "modulate:a", 0.0, EXIT_DURATION)
	else:
		modulate.a = 0
