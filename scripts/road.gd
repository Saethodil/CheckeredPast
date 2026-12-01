extends Node2D

class_name Road

@onready var entrance_marker: Marker2D = $Markers/Entrance
@onready var exit_marker: Marker2D = $Markers/Exit
@onready var ideal_path: Path2D = $IdealPath
@onready var flag_sprite: Sprite2D = $FinishArea/FlagSprite
@onready var road_sprite: Sprite2D = $Sprite2D
@onready var dirt_area: Area2D = $DirtArea
@onready var road_area: Area2D = $RoadArea

signal confetti_spawned

var confetti_items: Array[GPUParticles2D]:
	get():
		return [
			%Confetti,
			%Confetti2,
			%Confetti3,
			%Confetti4
		]

const CONFETTI_INTERITEM_SPAWN_DELAY: float = 0.3
const ENTRANCE_HEIGHT: float = 38.0

signal finished

func _on_dirt_area_body_entered(body: Node2D) -> void:
	pass

func _on_road_area_body_entered(body: Node2D) -> void:
	pass
	
func show_flag():
	flag_sprite.show()
	
func show_confetti():
	var tween = create_tween()
	for confetti_item in confetti_items:
		tween.tween_callback(func(): 
			confetti_item.emitting = true
			confetti_spawned.emit()
		)
		tween.tween_interval(CONFETTI_INTERITEM_SPAWN_DELAY)
	await tween.finished

func _on_finish_area_body_entered(body: Node2D) -> void:
	if body is Player:
		finished.emit()
