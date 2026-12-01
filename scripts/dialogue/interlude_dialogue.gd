class_name InterludeDialogue
extends MarginContainer

signal dialogue_finished

@onready var text_label = %TextLabel
@onready var text_panel = %Panel

var name_label: Label
var text_container: VBoxContainer
var avatar: Sprite2D
var avatar_panel: ColorRect
var text_entries: Array
var next_text_index = 0
var name_panel: Panel

const _interlude_opacity = 255

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dialogue_advance"):
		await hide_text()
		dialogue_finished.emit()  
	event.get_rid()

func play_dialogue() -> void:
	_show_next_text()

func _show_next_text():
	if next_text_index >= text_entries.size():
		dialogue_finished.emit()
	else:
		next_text_index += 1
		_show_text(text_entries[next_text_index - 1])

# Used to initiate the dialog sequence and show the message
func _show_text(text: String, tint: Color = Color8(255, 255, 255, _interlude_opacity)) -> void:

	if next_text_index == 1:
		text_label.text = text
		var stylebox = StyleBoxFlat.new()
		stylebox.bg_color = Color8(tint.r8, tint.g8, tint.b8, _interlude_opacity)
		text_panel.add_theme_stylebox_override("panel", stylebox)
		
		#animate the showing of the text
		var tween = create_tween()
		tween.tween_property(text_label, "modulate", Color.WHITE, .5)
		tween.play()
		await tween.finished

	#if the message is not the first in the series, hide the message and then show the new message
	else:
		var tween_hide = create_tween()
		tween_hide.tween_property(text_label, "modulate", Color.TRANSPARENT, 0.75)
		tween_hide.play()
		await tween_hide.finished
		
		text_label.text = text
		
		var tween_show = create_tween()
		tween_show.tween_property(text_label, "modulate", Color.WHITE, 0.75)
		tween_show.play()
		await tween_show.finished
		
	#TODO: Show indicator

func hide_text() -> void:
	var tween = create_tween()
	tween.tween_property(text_panel, "modulate", Color.TRANSPARENT, 0.5)
	tween.play()
	
	await tween.finished
	#self.queue_free()
