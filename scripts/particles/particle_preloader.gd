class_name ParticlePreloader
extends CanvasLayer

signal completed

@onready var render_container: Node2D = $RenderContainer
@onready var render_timer: Timer = $RenderTimer
@onready var progress_bar: ProgressBar = %ProgressBar

const DIRT = preload("res://scenes/particles/dirt.tscn")
const EXHAUST = preload("res://scenes/particles/exhaust.tscn")
const LEAVES = preload("res://scenes/particles/leaves.tscn")
const SLOW_SNOW = preload("res://scenes/particles/slow_snow.tscn")
const MEDIUM_SNOW = preload("res://scenes/particles/medium_snow.tscn")
const FAST_SNOW = preload("res://scenes/particles/fast_snow.tscn")

const SLOW_LEAVES = preload("res://scenes/particles/slow_leaves.tscn")
const MEDIUM_LEAVES = preload("res://scenes/particles/medium_leaves.tscn")
const FAST_LEAVES = preload("res://scenes/particles/fast_leaves.tscn")
const PUFF = preload("res://scenes/particles/puff.tscn")
const RAINBOW = preload("res://scenes/particles/rainbow.tscn")
const CONFETTI = preload("res://scenes/particles/confetti.tscn")

var all_particle_scenes: Array[PackedScene]:
	get():
		return [
			DIRT,
			EXHAUST,
			SLOW_SNOW,
			MEDIUM_SNOW,
			FAST_SNOW,
			SLOW_LEAVES,
			MEDIUM_LEAVES,
			FAST_LEAVES,
			PUFF,
			RAINBOW,
			CONFETTI
		]
		
var remaining_particle_scenes: Array[PackedScene]
var current_particle: Node

func _ready():
	progress_bar.value = 0
	remaining_particle_scenes = all_particle_scenes
	_load_next()

func _load_next():
	if current_particle && is_instance_valid(current_particle):
		current_particle.queue_free()
	if remaining_particle_scenes.is_empty():
		_on_complete()
	else:
		current_particle = remaining_particle_scenes.pop_back().instantiate()
		if current_particle is GPUParticles2D || current_particle is CPUParticles2D:
			current_particle.emitting = true
		render_container.add_child(current_particle)
		render_timer.start()

func _on_complete():
	completed.emit()
	queue_free()

func _on_render_timer_timeout():
	progress_bar.value += 100/all_particle_scenes.size()
	_load_next()
