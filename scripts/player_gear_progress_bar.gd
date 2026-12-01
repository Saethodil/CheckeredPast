extends Control

class_name PlayerGearProgressBar

@export var value: float = 0.0:
	set(new_value):
		if value != new_value:
			value = new_value
			queue_redraw()
		
@export var is_max: bool = false:
	set(new_value):
		if is_max != new_value:
			is_max = new_value
			queue_redraw()

@export var gear: int = 0:
	set(new_value):
		if gear != new_value:
			gear = new_value
			queue_redraw()

const OUTLINE_WIDTH: float = 1
const FILL_COLOR_UNDER = Color("63c4cc")
const FILL_COLOR_PERFECT = Color("c2d64f")
const FILL_COLOR_OVER = Color("c33c40")
const FILL_COLOR_MAX = Color("e1a845")
const GEAR_COLOR = Color("c57835")
const GEAR_SEPARATION = 1
const PERFECT_SEGMENT_OFFSET = 14
const OVER_SEGMENT_OFFSET = 18

const BACKGROUND_TEXTURE: Texture2D = preload("res://assets/sprites/gear_progress_mock_disabled.png")

func _draw() -> void:
	draw_texture(BACKGROUND_TEXTURE, Vector2.ZERO)
	
	var fill_max_width = size.x - (OUTLINE_WIDTH * 2) 
		
	if is_max:
		draw_rect(
			Rect2(
				Vector2(OUTLINE_WIDTH, OUTLINE_WIDTH),
				Vector2(
					fill_max_width,
					size.y - OUTLINE_WIDTH * 2
				)
			),
			FILL_COLOR_MAX
		)
	elif value > 0:
		var fill_under_max_width = PERFECT_SEGMENT_OFFSET - 1
		var fill_perfect_max_width = OVER_SEGMENT_OFFSET - PERFECT_SEGMENT_OFFSET
		var fill_over_max_width = size.x - OVER_SEGMENT_OFFSET - OUTLINE_WIDTH
		var fill_actual_width = value * fill_max_width
		draw_rect(
			Rect2(
				Vector2(OUTLINE_WIDTH, OUTLINE_WIDTH),
				Vector2(
					clampf(fill_actual_width, 0, fill_under_max_width),
					size.y - OUTLINE_WIDTH * 2
				)
			),
			FILL_COLOR_UNDER
		)
		draw_rect(
			Rect2(
				Vector2(PERFECT_SEGMENT_OFFSET, OUTLINE_WIDTH),
				Vector2(
					clampf(fill_actual_width - fill_under_max_width, 0, fill_perfect_max_width), 
					size.y - OUTLINE_WIDTH * 2
				)
			),
			FILL_COLOR_PERFECT
		)
		draw_rect(
			Rect2(
				Vector2(OVER_SEGMENT_OFFSET, OUTLINE_WIDTH),
				Vector2(
					clampf(fill_actual_width - fill_under_max_width - fill_perfect_max_width, 0, fill_over_max_width), 
					size.y - OUTLINE_WIDTH * 2
				)
			),
			FILL_COLOR_OVER
		)
	
	if gear > 0:
		for index in range(0, gear):
			draw_rect(
				Rect2(
					Vector2(OUTLINE_WIDTH + (index * GEAR_SEPARATION) + index, 0),
					Vector2(1, 2)
				),
				GEAR_COLOR
			)
		
