extends CanvasLayer

class_name Hud

@onready var sign: HudSign = $Control/VBoxContainer3/HudSign
@onready var countdown: HudCountdown = $Control/VBoxContainer/MarginContainer/HudCountdown
@onready var progress: HudProgressBar = $Control/HBoxContainer/HudProgressBar
@onready var standings: HudStandings = $Control/HBoxContainer/HudStandings
@onready var hint: HudHint = $Control/HudHint
