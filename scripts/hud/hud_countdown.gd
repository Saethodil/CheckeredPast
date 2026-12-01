extends CenterContainer

class_name HudCountdown

signal lights_out

@export var entrance_duration: float = 0.5
@export var first_light_delay: float = 0.5
@export var count_interval_duration: float = 1
@export var finish_delay_min: float = 0.5
@export var finish_delay_max: float = 1.0

@onready var one: HudCountdownLight = $"HBoxContainer/1"
@onready var two: HudCountdownLight = $"HBoxContainer/2"
@onready var three: HudCountdownLight = $"HBoxContainer/3"
@onready var sfx_warning: AudioStreamPlayer = $SFX/Warning
@onready var sfx_finish: AudioStreamPlayer = $SFX/Finish
@onready var light_container: Control = $HBoxContainer
@onready var go_label: Label = $GoLabel
@onready var countdown_timer: Timer = $CountdownTimer

func _ready():
	modulate.a = 0

var lights: Array[HudCountdownLight]:
	get():
		return [one, two, three]

func start():
	var appearance_tween = create_tween()
	appearance_tween.tween_property(self, "modulate:a", 1, entrance_duration)
	await appearance_tween.finished
	
	await _countdown(first_light_delay)
	
	for light in lights:
		light.state = HudCountdownLight.State.ON
		sfx_warning.play()
		await _countdown(count_interval_duration)
	var finish_delay_duration = randf_range(finish_delay_min, finish_delay_max)
	await _countdown(finish_delay_duration)
	
	for light in lights:
		light.state = HudCountdownLight.State.OFF
	
	light_container.modulate.a = 0
	
	sfx_finish.play()

	lights_out.emit()
	
	var go_appearance_tween = create_tween()
	go_appearance_tween.tween_property(go_label, "modulate:a", 1, 0.3)
	go_appearance_tween.tween_property(go_label, "modulate:a", 0, 0.5).set_delay(0.5)

func _countdown(duration: float):
	countdown_timer.wait_time = duration
	countdown_timer.start()
	await countdown_timer.timeout
