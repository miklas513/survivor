extends Node

const TEST_SAVE_PATH := "user://test_save_manager.cfg"

var _failures: int = 0


func _ready() -> void:
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.load_game()

	_check(not SaveManager.has_save_file(), "test starts without a save file")
	_check(
		int(SaveManager.data.get("version", 0)) == SaveManager.SAVE_VERSION,
		"default schema version"
	)
	_check(SaveManager.get_gold() == 0, "default gold is zero")
	_check(SaveManager.get_unlocked_characters() == ["mage"], "mage is unlocked by default")
	_check(SaveManager.get_selected_character() == &"mage", "mage is selected by default")
	_check(SaveManager.get_total_kills() == 0, "no lifetime kills by default")
	_check(SaveManager.get_highest_level() == 1, "highest level defaults to one")
	_check(SaveManager.get_boss_victories() == 0, "no boss victories by default")
	_check(SaveManager.get_unlocked_achievements().is_empty(), "no achievements by default")
	_check(is_equal_approx(SaveManager.get_master_volume(), 1.0), "master volume defaults to full")
	_check(is_equal_approx(SaveManager.get_sfx_volume(), 1.0), "sfx volume defaults to full")
	_check(is_equal_approx(SaveManager.get_music_volume(), 0.7), "music volume defaults to 70 %")
	_check(not SaveManager.is_audio_muted(), "audio is not muted by default")
	_check(SaveManager.get_permanent_upgrades().is_empty(), "no permanent upgrades by default")
	_check(int(SaveManager.get_best_run().get("time", -1.0)) == 0, "empty best run by default")

	SaveManager.reset_progress()
	_check(SaveManager.has_save_file(), "reset writes a save file")

	SaveManager.add_gold(120)
	_check(SaveManager.get_gold() == 120, "add_gold")
	_check(SaveManager.stage_spending(20), "stage_spending succeeds")
	_check(SaveManager.get_gold() == 100, "stage_spending subtracts")
	_check(not SaveManager.stage_spending(500), "stage_spending rejects too little gold")
	_check(SaveManager.get_gold() == 100, "failed spend leaves gold unchanged")

	SaveManager.set_permanent_upgrade(&"strength", 2)
	SaveManager.set_permanent_upgrade(&"vitality", 1)
	SaveManager.unlock_character(&"knight")
	SaveManager.discover(&"fireball")
	SaveManager.set_selected_character(&"knight")
	SaveManager.set_quest_progress(&"forest_main", 3)
	SaveManager.set_audio_settings(0.4, 0.6, true, 0.5)

	SaveManager.record_run({"time": 100.0, "kills": 10, "level": 3, "gold": 5, "victory": false})
	_check(
		is_equal_approx(float(SaveManager.get_best_run().get("time", 0.0)), 100.0),
		"first run becomes best"
	)
	SaveManager.record_run({"time": 240.0, "kills": 8, "level": 4, "gold": 6, "victory": false})
	_check(
		is_equal_approx(float(SaveManager.get_best_run().get("time", 0.0)), 240.0),
		"longer run becomes best"
	)
	SaveManager.record_run({"time": 60.0, "kills": 50, "level": 12, "gold": 9, "victory": true})
	_check(bool(SaveManager.get_best_run().get("victory", false)), "victory becomes best run")
	_check(SaveManager.unlock_achievement("Erster Kill"), "achievement unlock")
	_check(not SaveManager.unlock_achievement("Erster Kill"), "duplicate achievement is ignored")
	_check(SaveManager.save_game(), "save_game succeeds")

	SaveManager.data.clear()
	_check(SaveManager.load_game(), "load_game reads the saved file")
	_check(SaveManager.get_gold() == 100, "gold persists")
	_check(SaveManager.get_permanent_upgrade(&"strength") == 2, "permanent upgrade persists")
	_check(SaveManager.get_permanent_upgrade(&"vitality") == 1, "second permanent upgrade persists")
	_check(SaveManager.get_quest_progress(&"forest_main") == 3, "quest progress persists")
	_check(is_equal_approx(SaveManager.get_master_volume(), 0.4), "master volume persists")
	_check(is_equal_approx(SaveManager.get_sfx_volume(), 0.6), "sfx volume persists")
	_check(is_equal_approx(SaveManager.get_music_volume(), 0.5), "music volume persists")
	_check(SaveManager.is_audio_muted(), "audio mute persists")
	_check(SaveManager.is_discovered(&"fireball"), "discovery persists")
	_check(not SaveManager.is_discovered(&"plague"), "other upgrades stay unknown")
	_check(SaveManager.is_character_unlocked(&"mage"), "mage still unlocked")
	_check(SaveManager.is_character_unlocked(&"knight"), "character unlock persists")
	_check(SaveManager.get_selected_character() == &"knight", "selected character persists")
	_check(not SaveManager.is_character_unlocked(&"rogue"), "locked character stays locked")
	_check(SaveManager.get_total_kills() == 0, "record_run does not change lifetime kills")
	_check(SaveManager.is_achievement_unlocked("Erster Kill"), "achievement persists")

	var best := SaveManager.get_best_run()
	_check(bool(best.get("victory", false)), "best run victory flag persists")
	_check(is_equal_approx(float(best.get("time", 0.0)), 60.0), "best run time persists")
	_check(int(best.get("kills", 0)) == 50, "best run kills persist")
	_check(int(best.get("level", 0)) == 12, "best run level persists")
	_check(int(best.get("gold", 0)) == 9, "best run gold persists")

	print(
		"TEST_SAVE_MANAGER saved gold=",
		SaveManager.get_gold(),
		" strength=",
		SaveManager.get_permanent_upgrade(&"strength"),
		" best_time=",
		best.get("time", 0.0)
	)

	SaveManager.record_run({"time": 300.0, "kills": 99, "level": 20, "gold": 20, "victory": false})
	_check(
		bool(SaveManager.get_best_run().get("victory", false)), "defeat cannot replace a victory"
	)

	(
		SaveManager
		. complete_run(
			{
				"time": 10.0,
				"kills": 20,
				"level": 15,
				"gold": 0,
				"victory": true,
				"achievements": ["Erster Kill", "Level 5", "Erster Kill"],
			}
		)
	)
	_check(SaveManager.get_total_kills() == 20, "complete_run adds lifetime kills")
	_check(SaveManager.get_highest_level() == 15, "complete_run tracks highest level")
	_check(SaveManager.get_boss_victories() == 1, "complete_run counts boss victories")
	_check(
		SaveManager.get_unlocked_achievements() == ["Erster Kill", "Level 5"],
		"complete_run stores unique achievements"
	)

	SaveManager.data.clear()
	_check(SaveManager.load_game(), "achievements reload from disk")
	_check(SaveManager.is_achievement_unlocked("Level 5"), "new achievement persists")

	var legacy := ConfigFile.new()
	legacy.set_value(SaveManager.META_SECTION, "version", 0)
	legacy.set_value(SaveManager.META_SECTION, "gold", 42)
	_check(legacy.save(TEST_SAVE_PATH) == OK, "legacy save written")
	_check(SaveManager.load_game(), "legacy save loads")
	_check(
		int(SaveManager.data.get("version", 0)) == SaveManager.SAVE_VERSION,
		"legacy save is migrated"
	)
	_check(SaveManager.get_gold() == 42, "legacy gold is kept")
	_check(SaveManager.get_unlocked_characters() == ["mage"], "migration fills default characters")
	_check(SaveManager.get_selected_character() == &"mage", "migration fills the default character")
	_check(SaveManager.get_total_kills() == 0, "migration fills default lifetime kills")
	_check(SaveManager.get_highest_level() == 1, "migration fills the default highest level")
	_check(SaveManager.get_boss_victories() == 0, "migration fills default boss victories")
	_check(
		SaveManager.get_unlocked_achievements().is_empty(), "migration fills default achievements"
	)
	_check(
		is_equal_approx(SaveManager.get_master_volume(), 1.0),
		"migration fills default master volume"
	)
	_check(is_equal_approx(SaveManager.get_sfx_volume(), 1.0), "migration fills default sfx volume")
	_check(
		is_equal_approx(SaveManager.get_music_volume(), 0.7), "migration fills default music volume"
	)
	_check(not SaveManager.is_audio_muted(), "migration fills default audio mute")
	_check(SaveManager.get_permanent_upgrades().is_empty(), "migration fills default upgrades")
	_check(
		is_equal_approx(float(SaveManager.get_best_run().get("time", -1.0)), 0.0),
		"migration fills default best run"
	)

	_cleanup()
	_finish()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _cleanup() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _finish() -> void:
	if _failures == 0:
		print("TEST_SAVE_MANAGER OK")
	else:
		push_error("TEST_SAVE_MANAGER FAILED: %d issue(s)" % _failures)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_SAVE_MANAGER: " + message)
