extends CanvasLayer

@onready var curtain = $ColorRect

var is_fading: bool = false

const FADE_TIME = 0.7

func fade_in():
	is_fading = true
	var fade_in_tween = create_tween()
	fade_in_tween.tween_property(curtain, "modulate", Color.TRANSPARENT, FADE_TIME)
	fade_in_tween.play()
	await fade_in_tween.finished
	is_fading = false
	
func fade_out():
	is_fading = true
	var fade_out_tween = create_tween()
	fade_out_tween.tween_property(curtain, "modulate", Color.WHITE, FADE_TIME)
	fade_out_tween.play()
	await fade_out_tween.finished
	is_fading = false
	
func fade_out_in(hidden_action_callable: Callable):
	is_fading = true
	await fade_out()
	await hidden_action_callable.call()
	await fade_in()
	is_fading = false
