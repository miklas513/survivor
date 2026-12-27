extends Node3D

const TEST_SAVE_PATH := "user://test_audio_save.cfg"
const MIN_MUSIC_SECONDS := 120.0

var _failures: Array[String] = []
var _player: Node3D = null


func _ready() -> void:
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()
	AudioManager.apply_saved_settings()
	await get_tree().process_frame
	_verify_library()
	_verify_music()
	_verify_playback()
	_verify_mute()
	await _verify_gameplay_hooks()
	_verify_signal_hooks()
	_cleanup()
	await get_tree().process_frame
	_finish()


func _verify_library() -> void:
	var has_limiter := false
	for i in AudioServer.get_bus_effect_count(0):
		if AudioServer.get_bus_effect(0, i) is AudioEffectHardLimiter:
			has_limiter = true
	_check(has_limiter, "master bus has a safety limiter")
	var ids := AudioManager.get_loaded_sound_ids()
	_check(ids.size() == 11, "expected 11 loaded sounds, got %d" % ids.size())
	for id in ids:
		_check(AudioManager.get_sound_stream(id) != null, "missing stream for %s" % id)
	_check(AudioManager.get_loaded_music_ids().size() == 2, "expected 2 loaded music tracks")


func _verify_music() -> void:
	for track_id in AudioManager.get_loaded_music_ids():
		_verify_music_is_varied(track_id)
	_check(AudioManager.get_current_music() == &"menu", "menu music starts on boot")
	_check(AudioManager.is_music_playing(), "menu music is playing")
	_check(AudioManager.play_music(&"combat"), "combat music can start")
	_check(AudioManager.get_current_music() == &"combat", "combat track is current")
	RunManager.start_run()
	_check(AudioManager.get_current_music() == &"combat", "run start keeps combat music")
	RunManager.abort_run()
	_check(AudioManager.get_current_music() == &"menu", "abort returns to menu music")
	_check(not AudioManager.play_music(&"missing_track"), "unknown music is rejected")


func _verify_music_is_varied(track_id: StringName) -> void:
	var playlist := AudioManager.get_music_stream(track_id) as AudioStreamPlaylist
	_check(playlist != null and playlist.shuffle, "%s plays its sections shuffled" % track_id)
	var seconds := 0.0
	for index in playlist.stream_count:
		seconds += playlist.get_list_stream(index).get_length()
	_check(seconds >= MIN_MUSIC_SECONDS, "%s repeats after %d s" % [track_id, seconds])


func _verify_playback() -> void:
	AudioManager.set_muted(false)
	AudioManager.reset_cooldowns()
	_check(AudioManager.play_sfx(&"xp_pickup"), "xp_pickup should play")
	_check(AudioManager.get_last_played_id() == &"xp_pickup", "last sound should be xp_pickup")
	_check(AudioManager.get_active_sfx_count() > 0, "a player should be active")
	_check(not AudioManager.play_sfx(&"xp_pickup"), "cooldown should reject immediate replay")
	AudioManager.reset_cooldowns()
	_check(AudioManager.play_sfx(&"dash"), "dash should play after cooldown reset")
	_check(not AudioManager.play_sfx(&"missing_sound"), "unknown sound should be rejected")


func _verify_mute() -> void:
	AudioManager.set_muted(true)
	_check(AudioManager.is_muted(), "mute flag should be set")
	_check(not AudioManager.play_sfx(&"level_up"), "muted audio should not play")
	AudioManager.set_muted(false)
	AudioManager.reset_cooldowns()
	_check(AudioManager.play_sfx(&"level_up"), "unmuted audio should play")


func _verify_gameplay_hooks() -> void:
	AudioManager.reset_cooldowns()
	_player = load("res://scenes/player/player.tscn").instantiate() as Node3D
	add_child(_player)
	await get_tree().process_frame
	_player.call("take_damage", 10.0)
	_check(
		AudioManager.get_last_played_id() == &"player_hit", "player damage should play player_hit"
	)

	AudioManager.reset_cooldowns()
	var enemy := load("res://scenes/enemies/skeleton.tscn").instantiate() as Node3D
	add_child(enemy)
	await get_tree().process_frame
	enemy.call("take_damage", 1.0)
	_check(AudioManager.get_last_played_id() == &"enemy_hit", "enemy damage should play enemy_hit")
	AudioManager.reset_cooldowns()
	enemy.call("take_damage", 999.0)
	_check(AudioManager.get_last_played_id() == &"enemy_die", "enemy death should play enemy_die")

	AudioManager.reset_cooldowns()
	var miniboss := load("res://scenes/enemies/skeleton_warlord.tscn").instantiate() as Node3D
	add_child(miniboss)
	await get_tree().process_frame
	miniboss.call("take_damage", 999999.0)
	_check(AudioManager.get_last_played_id() == &"boss_die", "mini-boss death should play boss_die")

	AudioManager.reset_cooldowns()
	var xp := load("res://scenes/enemies/xp_crystal.tscn").instantiate() as Node3D
	add_child(xp)
	xp.global_position = _player.global_position
	await get_tree().physics_frame
	await get_tree().physics_frame
	_check(AudioManager.get_last_played_id() == &"xp_pickup", "xp pickup should play xp_pickup")

	AudioManager.reset_cooldowns()
	var crystal := load("res://scenes/quests/cursed_crystal.tscn").instantiate() as Node3D
	add_child(crystal)
	crystal.call("collect")
	_check(
		AudioManager.get_last_played_id() == &"crystal_pickup",
		"cursed crystal should play crystal_pickup"
	)


func _verify_signal_hooks() -> void:
	AudioManager.reset_cooldowns()
	RunManager.leveled_up.emit(2)
	_check(AudioManager.get_last_played_id() == &"level_up", "level up should play level_up")

	AudioManager.reset_cooldowns()
	QuestManager.quest_completed.emit(&"challenge_kills")
	_check(
		AudioManager.get_last_played_id() == &"quest_complete",
		"quest completion should play quest_complete"
	)

	AudioManager.reset_cooldowns()
	RunManager.run_won.emit({})
	_check(AudioManager.get_last_played_id() == &"victory", "victory should play victory")

	AudioManager.reset_cooldowns()
	RunManager.run_ended.emit({})
	_check(AudioManager.get_last_played_id() == &"defeat", "defeat should play defeat")


func _cleanup() -> void:
	AudioManager.stop_all()
	AudioManager.set_muted(false)
	AudioManager.reset_cooldowns()
	RunManager.abort_run()
	for child in get_children():
		child.queue_free()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _check(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)


func _finish() -> void:
	if _failures.is_empty():
		print(
			(
				"TEST_AUDIO sounds=%d music=%d"
				% [
					AudioManager.get_loaded_sound_ids().size(),
					AudioManager.get_loaded_music_ids().size()
				]
			)
		)
		print("TEST_AUDIO OK")
		return
	for failure in _failures:
		push_error("TEST_AUDIO FAILED: " + failure)
