extends CanvasLayer

class_name GameEnd

@onready var garage_background: TextureRect = $GarageBackground
@onready var pizza_background: TextureRect = $PizzaBackground
@onready var thanks_text: MarginContainer = $MarginContainer
@onready var slow_leaves: GPUParticles2D = $SlowLeaves

func _ready():
	var distance = get_viewport().get_visible_rect().size.y - 560
	var bg_tween = create_tween()
	bg_tween.tween_property(garage_background, "position", Vector2(garage_background.position.x, distance), 1)
	bg_tween.tween_interval(3)
	await bg_tween.finished
	await FadeTransition.fade_out_in(func(): 
		slow_leaves.emitting = false
		slow_leaves.hide()
		pizza_background.show()
		thanks_text.show()
	)
