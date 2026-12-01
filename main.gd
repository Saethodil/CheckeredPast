extends Node2D

@onready var game_container: Node = $GameContainer
@onready var menu_container: Node = $MenuContainer

const MENU_SCENE: PackedScene = preload("res://scenes/menus/main_menu.tscn")
const CREDITS_SCENE: PackedScene = preload("res://scenes/menus/credits.tscn")
const SETTINGS_SCENE: PackedScene = preload("res://scenes/menus/settings.tscn")
const GAME_MANAGER_SCENE: PackedScene = preload("res://scenes/game_manager.tscn")

func _show_main_menu():
	var menu_scene = MENU_SCENE.instantiate() as MainMenu
	menu_scene.play_requested.connect(_on_menu_play_requested.bind(menu_scene))
	menu_scene.credits_requested.connect(_on_menu_credits_requested.bind(menu_scene))
	menu_scene.settings_requested.connect(_on_menu_settings_requested.bind(menu_scene))
	menu_scene.continue_requested.connect(_on_menu_continue_requested.bind(menu_scene))
	menu_container.add_child(menu_scene)

func _on_menu_continue_requested(main_menu: Node2D):
	await FadeTransition.fade_out_in(func():
		await BackgroundMusicPlayer.stop_background()
		main_menu.queue_free()
		var game_manager_scene = GAME_MANAGER_SCENE.instantiate() as GameManager
		game_manager_scene.menu_requested.connect(_on_game_menu_requested)
		game_manager_scene.segment_index = GameState.get_data_value(GameState.DATA_KEY_SEGMENT_INDEX)
		#game_scene.game_finished.connect(_on_game_finished)
		game_container.add_child(game_manager_scene)
	)

func _on_menu_play_requested(main_menu: Node2D):
	await FadeTransition.fade_out_in(func():
		await BackgroundMusicPlayer.stop_background()
		main_menu.queue_free()
		var game_manager_scene = GAME_MANAGER_SCENE.instantiate() as GameManager
		game_manager_scene.menu_requested.connect(_on_game_menu_requested)
		#game_scene.game_finished.connect(_on_game_finished)
		game_container.add_child(game_manager_scene)
	)
	
func _on_menu_credits_requested(main_menu: Node2D):
	await FadeTransition.fade_out_in(func():
		var credits_scene = CREDITS_SCENE.instantiate() as Credits
		credits_scene.back_pressed.connect(_on_credits_back_pressed.bind(credits_scene))
		main_menu.queue_free()
		menu_container.add_child(credits_scene)
	)
	
func _on_menu_settings_requested(main_menu: Node2D):
	await FadeTransition.fade_out_in(func():
		var settings_scene = SETTINGS_SCENE.instantiate() as Settings
		settings_scene.back_pressed.connect(_on_settings_back_pressed.bind(settings_scene))
		main_menu.queue_free()
		menu_container.add_child(settings_scene)
	)

func _on_credits_back_pressed(credits: CanvasLayer):
	await FadeTransition.fade_out_in(func(): 
		_show_main_menu()
		credits.queue_free()
	)
	
func _on_settings_back_pressed(settings: CanvasLayer):
	await FadeTransition.fade_out_in(func(): 
		_show_main_menu()
		settings.queue_free()
	)
	
func _on_particle_preloader_completed() -> void:
	await FadeTransition.fade_out_in(func(): 
		_show_main_menu()
	)

func _on_game_menu_requested():
	await FadeTransition.fade_out_in(func(): 
		_show_main_menu()
	)
	
	#race.queue_free()
	#background_music_player.play()
