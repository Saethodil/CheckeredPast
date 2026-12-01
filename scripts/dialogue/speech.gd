class_name Speech

extends VBoxContainer

@onready var text_panel: Panel = %TextPanel
@onready var text_container: VBoxContainer = %TextContainer
@onready var text_label: RichTextLabel = %TextLabel
@onready var next_indicator: MarginContainer = %NextIndicatorContainer
@onready var name_label: Label = %NameLabel
@onready var avatar: TextureRect = %Avatar
@onready var avatar_panel: ColorRect = %AvatarPanel
@onready var name_panel: Panel = %NamePanel

var button_tween: Tween
