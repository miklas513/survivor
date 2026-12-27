extends Node

const TEST_SAVE_PATH := "user://test_settings_save.cfg"
const SETTINGS_SCENE := "res://scenes/settings/settings.tscn"

var _settings: Node = null
var _failures: int = 0


func _ready() -> void:
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()
	AudioManager.apply_saved_settings()

	_settings = load(SETTINGS_SCENE).instantiate()
	add_child(_settings)
	await get_tree().process_frame

	_verify_initial_state()
	_verify_changes()
	_verify_persistence()
	_cleanup()
	_finish()


func _verify_initial_state() -> void:
	var master := _settings.call("get_master_slider") as HSlider
	var music := _settings.call("get_music_slider") as HSlider
	var sfx := _settings.call("get_sfx_slider") as HSlider
	var mute := _settings.call("get_mute_check") as CheckButton
	_check(master != null and is_equal_approx(master.value, 1.0), "master starts at 100 %")
	_check(music != null and is_equal_approx(music.value, 0.7), "music starts at 70 %")
	_check(sfx != null and is_equal_approx(sfx.value, 1.0), "sfx starts at 100 %")
	_check(mute != null and not mute.button_pressed, "audio starts unmuted")
	var touch := _settings.call("get_touch_check") as CheckButton
	_check(touch != null and not touch.button_pressed, "desktop touch controls start off")
	_check(_settings.call("get_master_value_text") == "100 %", "master label starts at 100 %")
	_check(_settings.call("get_music_value_text") == "70 %", "music label starts at 70 %")
	_check(_settings.call("get_sfx_value_text") == "100 %", "sfx label starts at 100 %")
	_check(AudioServer.get_bus_index(&"SFX") != -1, "SFX bus exists")
	_check(AudioServer.get_bus_index(&"Music") != -1, "Music bus exists")
	_check(
		is_equal_approx(AudioManager.get_master_volume(), 1.0), "audio manager uses saved master"
	)
	_check(is_equal_approx(AudioManager.get_music_volume(), 0.7), "audio manager uses saved music")
	_check(is_equal_approx(AudioManager.get_sfx_volume(), 1.0), "audio manager uses saved sfx")


func _verify_changes() -> void:
	_settings.call("set_master_volume", 0.35)
	_settings.call("set_music_volume", 0.25)
	_settings.call("set_sfx_volume", 0.6)
	_settings.call("set_muted", true)
	(_settings.call("get_touch_check") as CheckButton).button_pressed = true
	_check(SaveManager.is_touch_controls_on_desktop(), "touch controls setting is saved")

	_check(is_equal_approx(SaveManager.get_master_volume(), 0.35), "master setting is saved")
	_check(is_equal_approx(SaveManager.get_sfx_volume(), 0.6), "sfx setting is saved")
	_check(is_equal_approx(SaveManager.get_music_volume(), 0.25), "music setting is saved")
	_check(SaveManager.is_audio_muted(), "mute setting is saved")
	_check(is_equal_approx(AudioManager.get_master_volume(), 0.35), "master applies live")
	_check(is_equal_approx(AudioManager.get_sfx_volume(), 0.6), "sfx applies live")
	_check(is_equal_approx(AudioManager.get_music_volume(), 0.25), "music applies live")
	_check(AudioManager.is_muted(), "mute applies live")
	_check(_settings.call("get_master_value_text") == "35 %", "master label updates")
	_check(_settings.call("get_music_value_text") == "25 %", "music label updates")
	_check(_settings.call("get_sfx_value_text") == "60 %", "sfx label updates")
	_check(_settings.call("get_status_text") == "Gespeichert.", "save status is shown")


func _verify_persistence() -> void:
	SaveManager.data.clear()
	_check(SaveManager.load_game(), "audio settings reload")
	_check(is_equal_approx(SaveManager.get_master_volume(), 0.35), "master persists")
	_check(is_equal_approx(SaveManager.get_sfx_volume(), 0.6), "sfx persists")
	_check(is_equal_approx(SaveManager.get_music_volume(), 0.25), "music persists")
	_check(SaveManager.is_audio_muted(), "mute persists")
	_check(SaveManager.is_touch_controls_on_desktop(), "touch controls setting persists")
	_check(is_equal_approx(AudioManager.get_master_volume(), 0.35), "reload applies master")
	_check(is_equal_approx(AudioManager.get_sfx_volume(), 0.6), "reload applies sfx")
	_check(is_equal_approx(AudioManager.get_music_volume(), 0.25), "reload applies music")
	_check(AudioManager.is_muted(), "reload applies mute")


func _cleanup() -> void:
	if _settings != null:
		_settings.queue_free()
		_settings = null
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _finish() -> void:
	if _failures == 0:
		print("TEST_SETTINGS OK master=35 music=25 sfx=60 muted=true")
	else:
		push_error("TEST_SETTINGS FAILED: %d issue(s)" % _failures)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_SETTINGS: " + message)
