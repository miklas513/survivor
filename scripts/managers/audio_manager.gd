extends Node
## Autoload "AudioManager": pooled SFX and looping music for gameplay and meta events.

const POOL_SIZE: int = 16
const DEFAULT_COOLDOWN_MS: int = 45
const SFX_BUS: StringName = &"SFX"
const MUSIC_BUS: StringName = &"Music"
const MUSIC_VOLUME_DB: float = -6.0

const SFX_PATHS := {
	"player_hit": "res://assets/audio/sfx/player_hit.wav",
	"enemy_hit": "res://assets/audio/sfx/enemy_hit.wav",
	"enemy_die": "res://assets/audio/sfx/enemy_die.wav",
	"dash": "res://assets/audio/sfx/dash.wav",
	"xp_pickup": "res://assets/audio/sfx/xp_pickup.wav",
	"crystal_pickup": "res://assets/audio/sfx/crystal_pickup.wav",
	"level_up": "res://assets/audio/sfx/level_up.wav",
	"quest_complete": "res://assets/audio/sfx/quest_complete.wav",
	"boss_die": "res://assets/audio/sfx/boss_die.wav",
	"victory": "res://assets/audio/sfx/victory.wav",
	"defeat": "res://assets/audio/sfx/defeat.wav",
}

const MUSIC_PATHS := {
	"menu": "res://assets/audio/music/menu_theme.wav",
	"combat": "res://assets/audio/music/combat_theme.wav",
}

var _streams: Dictionary = {}
var _music_streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer = null
var _next_index: int = 0
var _last_played: Dictionary = {}
var _last_played_id: StringName = &""
var _current_music: StringName = &""
var _music_playing: bool = false
var _muted: bool = false
var _master_volume: float = 1.0
var _sfx_volume: float = 1.0
var _music_volume: float = 0.7
var _simulated_active: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_master_limiter()
	_ensure_bus(SFX_BUS)
	_ensure_bus(MUSIC_BUS)
	_load_streams()
	_load_music()
	_build_pool()
	_build_music_player()
	SaveManager.save_loaded.connect(apply_saved_settings)
	SaveManager.audio_settings_changed.connect(apply_saved_settings)
	RunManager.run_started.connect(_on_run_started)
	RunManager.run_aborted.connect(_on_run_aborted)
	RunManager.leveled_up.connect(_on_leveled_up)
	RunManager.run_won.connect(_on_run_won)
	RunManager.run_ended.connect(_on_run_ended)
	QuestManager.quest_completed.connect(_on_quest_completed)
	apply_saved_settings()
	play_music(&"menu")


func play_sfx(id: StringName, volume_db: float = 0.0, pitch_variation: float = 0.0) -> bool:
	if _muted:
		return false

	var key := String(id)
	var stream: AudioStream = _streams.get(key)
	if stream == null:
		return false

	var now := Time.get_ticks_msec()
	var last := int(_last_played.get(key, -DEFAULT_COOLDOWN_MS * 10))
	if now - last < DEFAULT_COOLDOWN_MS:
		return false
	_last_played[key] = now
	_last_played_id = id

	if DisplayServer.get_name() == "headless":
		_simulated_active += 1
		return true

	var player := _next_player()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	player.play()
	return true


func play_music(track_id: StringName) -> bool:
	var key := String(track_id)
	var stream: AudioStream = _music_streams.get(key)
	if stream == null:
		return false
	if _current_music == track_id and is_music_playing():
		return true

	_current_music = track_id
	if DisplayServer.get_name() == "headless":
		_music_playing = true
		return true

	_music_player.stream = stream
	_music_player.play()
	_music_playing = true
	return true


func stop_music() -> void:
	_current_music = &""
	_music_playing = false
	if _music_player != null:
		_music_player.stop()


func reset_cooldowns() -> void:
	_last_played.clear()


func apply_saved_settings() -> void:
	set_master_volume(SaveManager.get_master_volume())
	set_sfx_volume(SaveManager.get_sfx_volume())
	set_music_volume(SaveManager.get_music_volume())
	set_muted(SaveManager.is_audio_muted())


func set_master_volume(value: float) -> void:
	_master_volume = clampf(value, 0.0, 1.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(_master_volume, 0.001)))
	AudioServer.set_bus_mute(0, _master_volume <= 0.001 or _muted)


func get_master_volume() -> float:
	return _master_volume


func set_sfx_volume(value: float) -> void:
	_sfx_volume = clampf(value, 0.0, 1.0)
	_apply_bus_volume(SFX_BUS, _sfx_volume)


func get_sfx_volume() -> float:
	return _sfx_volume


func set_music_volume(value: float) -> void:
	_music_volume = clampf(value, 0.0, 1.0)
	_apply_bus_volume(MUSIC_BUS, _music_volume)


func get_music_volume() -> float:
	return _music_volume


func stop_all() -> void:
	_simulated_active = 0
	for player in _players:
		player.stop()


func set_muted(value: bool) -> void:
	_muted = value
	set_master_volume(_master_volume)
	set_sfx_volume(_sfx_volume)
	set_music_volume(_music_volume)
	if _muted:
		stop_all()


func is_muted() -> bool:
	return _muted


func toggle_muted() -> bool:
	set_muted(not _muted)
	return _muted


func get_loaded_sound_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for key in _streams.keys():
		ids.append(StringName(key))
	return ids


func get_loaded_music_ids() -> Array[StringName]:
	var ids: Array[StringName] = []
	for key in _music_streams.keys():
		ids.append(StringName(key))
	return ids


func get_sound_stream(id: StringName) -> AudioStream:
	return _streams.get(String(id))


func get_current_music() -> StringName:
	return _current_music


func is_music_playing() -> bool:
	if DisplayServer.get_name() == "headless":
		return _music_playing
	return _music_player != null and _music_player.playing


func get_active_sfx_count() -> int:
	if DisplayServer.get_name() == "headless":
		return _simulated_active
	var count := 0
	for player in _players:
		if player.playing:
			count += 1
	return count


func get_last_played_id() -> StringName:
	return _last_played_id


func _load_streams() -> void:
	for key in SFX_PATHS.keys():
		var stream := load(SFX_PATHS[key]) as AudioStream
		if stream != null:
			_streams[key] = stream


func _load_music() -> void:
	for key in MUSIC_PATHS.keys():
		var source := load(MUSIC_PATHS[key]) as AudioStreamWAV
		if source == null:
			continue
		var stream := source.duplicate() as AudioStreamWAV
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		var bytes_per_frame := 2 * (2 if stream.stereo else 1)
		stream.loop_end = stream.data.size() / bytes_per_frame
		_music_streams[key] = stream


func _build_pool() -> void:
	for i in POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.name = "SfxPlayer%d" % i
		player.process_mode = Node.PROCESS_MODE_ALWAYS
		player.bus = SFX_BUS
		add_child(player)
		_players.append(player)


func _build_music_player() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_music_player.bus = MUSIC_BUS
	_music_player.volume_db = MUSIC_VOLUME_DB
	add_child(_music_player)


func _next_player() -> AudioStreamPlayer:
	for player in _players:
		if not player.playing:
			return player
	var player := _players[_next_index]
	_next_index = (_next_index + 1) % _players.size()
	return player


func _ensure_master_limiter() -> void:
	var master_index := 0
	for i in AudioServer.get_bus_effect_count(master_index):
		if AudioServer.get_bus_effect(master_index, i) is AudioEffectHardLimiter:
			return
	var limiter := AudioEffectHardLimiter.new()
	limiter.ceiling_db = -1.0
	limiter.release = 0.12
	AudioServer.add_bus_effect(master_index, limiter)


func _ensure_bus(bus_name: StringName) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, "Master")


func _apply_bus_volume(bus_name: StringName, value: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index == -1:
		return
	AudioServer.set_bus_volume_db(index, linear_to_db(maxf(value, 0.001)))
	AudioServer.set_bus_mute(index, value <= 0.001)


func _on_run_started() -> void:
	reset_cooldowns()
	play_music(&"combat")


func _on_run_aborted() -> void:
	play_music(&"menu")


func _on_leveled_up(_new_level: int) -> void:
	play_sfx(&"level_up", -5.0)


func _on_run_won(_stats: Dictionary) -> void:
	play_sfx(&"victory", -3.0)
	play_music(&"menu")


func _on_run_ended(_stats: Dictionary) -> void:
	play_sfx(&"defeat", -3.0)
	play_music(&"menu")


func _on_quest_completed(id: StringName) -> void:
	if id == &"forest_enter":
		return
	play_sfx(&"quest_complete", -4.0)
