extends Node2D

class_name Race

signal lost(placement: int)
signal finished

@export var level: Level

@onready var hud: Hud = $Hud
@onready var camera: RaceCamera = $Camera2D
@onready var player: Player = $Player
@onready var level_manager: LevelManager = $LevelManager
@onready var sfx_sign_up: AudioStreamPlayer = $SFX/SignUp
@onready var sfx_sign_down: AudioStreamPlayer = $SFX/SignDown
@onready var sfx_sign_straight: AudioStreamPlayer = $SFX/SignStraight
@onready var sfx_sign_up_long: AudioStreamPlayer = $SFX/SignUpLong
@onready var sfx_sign_down_long: AudioStreamPlayer = $SFX/SignDownLong
@onready var sfx_confetti: AudioStreamPlayer = $SFX/Confetti
@onready var background_sprite: Sprite2D = $Background/Sprite
@onready var snow: Snow = $VFX/Snow
@onready var leaves: Leaves = $VFX/Leaves

const START_DELAY = 1.0

func _ready():
	BackgroundMusicPlayer.play_background_by_name(level.music)
	background_sprite.texture = level.background
	
	level_manager.level = level
	await level_manager.setup()
	
	match level.vfx:
		Level.VFX.SNOW:
			snow.enabled = true
		Level.VFX.LEAVES:
			leaves.enabled = true
	
	camera.set_bounds(level_manager.bounds, Road.ENTRANCE_HEIGHT)
	player.min_limit_position = camera.limit_top + (hud.progress.size.y * 2)
	player.max_limit_position = camera.limit_bottom
	player.global_position = level_manager.start_position
	player.target_waypoint = level_manager.waypoints[0]
	hud.standings.placement = level_manager.drivatars.size() + 1
	
	await get_tree().create_timer(START_DELAY).timeout
	await hud.countdown.start()
	_on_start()

func _physics_process(_delta: float):
	var current_speed = player.current_speed_kmh
	leaves.speed = int(current_speed)
	snow.speed = int(current_speed)
	_update_placement()
	
func _update_placement():
	var player_offset = player.global_position.x
	var placement = 1
	for drivatar in level_manager.drivatars:
		if drivatar.global_position.x > player_offset:
			placement += 1
	hud.standings.placement = placement
	
func _on_start():
	player.state = Player.State.DRIVING
	for drivatar in level_manager.drivatars:
		drivatar.state = Drivatar.State.DRIVING

func _on_player_gear_shifted(direction: int, perfect: bool):
	if direction == 1:
		camera.boost()

func _on_level_manager_sign_started(texture: Texture2D, background: Texture2D, direction: Vector2) -> void:
	var stream_player: AudioStreamPlayer
	if direction == Vector2.UP:
		stream_player = sfx_sign_up
	elif direction == Vector2.DOWN:
		stream_player = sfx_sign_down
	elif direction.y < Vector2.UP.y:
		stream_player = sfx_sign_up_long
	elif direction.y > Vector2.DOWN.y:
		stream_player = sfx_sign_down_long
	else:
		stream_player = sfx_sign_straight

	hud.sign.appear(texture, background)
	stream_player.play()

func _on_level_manager_sign_ended() -> void:
	hud.sign.disappear()

func _on_level_manager_finished(road: Road) -> void:
	hud.progress.value = 1.0
	if hud.standings.placement == 1:
		road.confetti_spawned.connect(func():
			sfx_confetti.play()	
		)
		await road.show_confetti()
		finished.emit()
	else:
		lost.emit(hud.standings.placement)

func _on_player_waypoint_reached(index: int) -> void:
	if level_manager.is_finished: return
	hud.progress.value = float(index + 1) / float(level_manager.waypoints.size())
