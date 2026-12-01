extends AudioStreamPlayer

enum BackgroundTrack {
	GARAGE,
	TRAINING,
	REX,
	RACE,
	RACE_2,
	RACE_3,
	VICTORY,
	MENU
}

var background_stream_playback: AudioStreamPlaybackInteractive:
	get():
		return get_stream_playback()
		
func is_playing_track(track: BackgroundTrack) -> bool:
	return playing && _get_clip_index(track) == background_stream_playback.get_current_clip_index()
	
func play_background_by_name(track_name: String):
	play_background(_get_track_by_name(track_name))
	
func play_background(track: BackgroundTrack):
	if !playing:
		volume_db = 0
		stream.initial_clip = _get_clip_index(track)
		play()

	var clip_name = _get_clip_name(track)
	var current_clip_name = stream.get_clip_name(background_stream_playback.get_current_clip_index())
	if current_clip_name == clip_name:
		return
		
	background_stream_playback.switch_to_clip_by_name(clip_name)

func stop_background(duration: float = 1.0):
	if !playing: return
	
	if duration > 0:
		var tween = get_tree().create_tween()
		tween.tween_property(self, "volume_linear", 0, duration)
		await tween.finished
	
	stop()
	
func _get_clip_index(track: BackgroundTrack) -> int:
	match track:
		BackgroundTrack.GARAGE:
			return 0
		BackgroundTrack.TRAINING:
			return 1
		BackgroundTrack.REX:
			return 2
		BackgroundTrack.RACE:
			return 3
		BackgroundTrack.VICTORY:
			return 4
		BackgroundTrack.MENU:
			return 5
		BackgroundTrack.RACE_2:
			return 6
		BackgroundTrack.RACE_3:
			return 7
		_:
			return -1

func _get_clip_name(track: BackgroundTrack) -> String:
	match track:
		BackgroundTrack.GARAGE:
			return "garage"
		BackgroundTrack.TRAINING:
			return "training"
		BackgroundTrack.REX:
			return "rex"
		BackgroundTrack.RACE:
			return "race"
		BackgroundTrack.RACE_2:
			return "race_2"
		BackgroundTrack.RACE_3:
			return "race_3"
		BackgroundTrack.VICTORY:
			return "victory"
		BackgroundTrack.MENU:
			return "menu"
		_:
			return ""
			
func _get_track_by_name(clip_name: String) -> BackgroundTrack:
	match clip_name:
		"garage":
			return BackgroundTrack.GARAGE
		"training":
			return BackgroundTrack.TRAINING
		"rex":
			return BackgroundTrack.REX
		"race":
			return BackgroundTrack.RACE
		"race_2":
			return BackgroundTrack.RACE_2
		"race_3":
			return BackgroundTrack.RACE_3
		"victory":
			return BackgroundTrack.VICTORY
		"menu":
			return BackgroundTrack.MENU
		_:
			return BackgroundTrack.GARAGE
