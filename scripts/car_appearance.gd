extends Node2D

class_name CarAppearance

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var flash_animation_player: AnimationPlayer = $FlashAnimationPlayer
@onready var dirt_particles: CPUParticles2D = $Dirt
@onready var body_sprite: Sprite2D = $BodySprite
@onready var stripe_sprite: Sprite2D = $StripeSprite

func update_theme(body_color: Color, stripe_color: Color):
	body_sprite.modulate = body_color
	stripe_sprite.modulate = stripe_color
	
func drive():
	animation_player.play("drive")
	
func flash():
	flash_animation_player.play("flash")
	
func dirt_started():
	dirt_particles.emitting = true
	
func dirt_ended():
	dirt_particles.emitting = false
