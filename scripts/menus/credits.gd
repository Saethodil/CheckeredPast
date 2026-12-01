extends CanvasLayer
class_name Credits

signal back_pressed

@onready var back_button = %BackButton
@onready var title_label = %TitleLabel
@onready var content_label = %ContentLabel
@onready var scroll_container = %ScrollContainer
@onready var up_button = %UpButton
@onready var down_button = %DownButton

const SCROLL_MOVEMENT = 48

var engine_license = """
Copyright (c) 2014-present Godot Engine contributors.
Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.

Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
"""

var attributions = [
	{
		"title": "Game Off 2026",
		"body": (
			"This game was created by Saethodil and the_salty_pretzel for Game Off 2026, where the theme was \"Shift\"."
		),
		"scroll_visible": false
	},
	{ 
		"title": "Godot Engine",
		"body": "This game uses Godot Engine, available under the following license:\n%s" % engine_license,
		"scroll_visible": true
	},
	{
		"title": "Font",
		"body": (
			"This game uses the following fonts:" +
			"\n\n" +  
			"º \"Finger Paint\", a font by Carrois Apostrophe (Ralph du Carrois), available under the SIL Open Font License (OFL) Version 1.1." +
			"\n\n" +
			"º \"Nanum Pen Script\", a font by  Sandoll Communication, available under the SIL Open Font License (OFL) Version 1.1." +
			"\n\n" + 
			"º \"Supersoft\", a font by ChevyRay."
		),
		"scroll_visible": true
	},
	{
		"title": "Color Palette",
		"body": (
			"This game uses \"Comfy52 Palette\", a color palette by bess from Lospec Palette List."
		),
		"scroll_visible": false
	},
	{
		"title": "Tutorials",
		"body": (
			"º \"Godot 4.5+ Top Down Racer 2D\", a YouTube tutorial playlist by Bluefever Software."
		),
		"scroll_visible": false
	}
]

var attribution_index = 0

func _ready():
	back_button.grab_focus()
	_update_attribution(attribution_index)
	
func _update_attribution(index):
	attribution_index = index
	var attribution = attributions[attribution_index]
	title_label.text = attribution["title"]
	content_label.text = attribution["body"]
	var scroll_visible = attribution["scroll_visible"]
	up_button.visible = scroll_visible
	down_button.visible = scroll_visible
	scroll_container.scroll_vertical = 0
	
func _scroll(amount):
	scroll_container.scroll_vertical += amount

func _on_back_button_pressed():
	back_pressed.emit()
	
func _on_left_button_pressed():
	_update_attribution((attribution_index - 1) % attributions.size())

func _on_right_button_pressed():
	_update_attribution((attribution_index + 1) % attributions.size())

func _on_up_button_pressed():
	_scroll(-SCROLL_MOVEMENT)

func _on_down_button_pressed():
	_scroll(SCROLL_MOVEMENT)
