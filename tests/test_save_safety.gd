extends Node

const TEST_SAVE_PATH := "user://test_save_safety.cfg"
const BACKUP_PATH := TEST_SAVE_PATH + SaveFile.BACKUP_SUFFIX
const DAMAGED_PATH := TEST_SAVE_PATH + SaveFile.DAMAGED_SUFFIX
const UNFINISHED_PATH := TEST_SAVE_PATH + SaveFile.UNFINISHED_SUFFIX
const EARLIER_GOLD := 4000
const LATEST_GOLD := 5000

var _failures: int = 0


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE_PATH
	_check_every_cut_keeps_progress()
	_check_missing_save_uses_backup()
	_check_damaged_backup_is_not_used()
	_check_first_save_after_recovery_keeps_backup()
	_check_unfinished_save_is_ignored()
	_check_failed_save_keeps_the_old_one()
	_check_save_from_before_the_end_mark_loads()
	_cleanup()
	_finish()


func _check_every_cut_keeps_progress() -> void:
	_write_two_saves()
	var complete := FileAccess.get_file_as_string(TEST_SAVE_PATH)
	var backup := FileAccess.get_file_as_string(BACKUP_PATH)
	for length in complete.strip_edges().length():
		_write(TEST_SAVE_PATH, complete.left(length))
		_write(BACKUP_PATH, backup)
		_check(SaveManager.load_game(), "a save cut to %d characters loads its backup" % length)
		_check(SaveManager.get_gold() == EARLIER_GOLD, "a cut to %d keeps the gold" % length)
		_check(SaveManager.is_character_unlocked(&"knight"), "a cut to %d keeps heroes" % length)


func _check_missing_save_uses_backup() -> void:
	_write_two_saves()
	DirAccess.remove_absolute(TEST_SAVE_PATH)
	_check(SaveManager.load_game(), "a missing save loads its backup")
	_check(SaveManager.get_gold() == EARLIER_GOLD, "the backup holds the earlier gold")


func _check_damaged_backup_is_not_used() -> void:
	_write_two_saves()
	var half := FileAccess.get_file_as_string(TEST_SAVE_PATH).left(60)
	_write(TEST_SAVE_PATH, half)
	_write(BACKUP_PATH, half)
	_check(not SaveManager.load_game(), "two damaged files cannot be loaded")
	_check(SaveManager.get_gold() == 0, "two damaged files start a fresh save")
	SaveManager.save_game()
	_check(FileAccess.get_file_as_string(DAMAGED_PATH) == half, "the damaged save is kept aside")


func _check_first_save_after_recovery_keeps_backup() -> void:
	_write_two_saves()
	_write(TEST_SAVE_PATH, "")
	SaveManager.load_game()
	SaveManager.add_gold(1)
	_write(TEST_SAVE_PATH, "")
	_check(SaveManager.load_game(), "the backup survives the first save after a recovery")
	_check(SaveManager.get_gold() == EARLIER_GOLD, "the backup is never replaced by a damaged save")


func _check_unfinished_save_is_ignored() -> void:
	_write_two_saves()
	_write(UNFINISHED_PATH, "[meta]\n\nvers")
	_check(SaveManager.load_game(), "an unfinished save does not stop loading")
	_check(SaveManager.get_gold() == LATEST_GOLD, "the finished save is used")
	SaveManager.add_gold(1)
	_check(not FileAccess.file_exists(UNFINISHED_PATH), "saving leaves no unfinished file")


func _check_failed_save_keeps_the_old_one() -> void:
	_write_two_saves()
	DirAccess.make_dir_absolute(UNFINISHED_PATH)
	SaveManager.data["gold"] = 1
	_check(not SaveManager.save_game(), "a save that cannot be written reports failure")
	DirAccess.remove_absolute(UNFINISHED_PATH)
	SaveManager.load_game()
	_check(SaveManager.get_gold() == LATEST_GOLD, "a failed save leaves the old one alone")


func _check_save_from_before_the_end_mark_loads() -> void:
	_delete_files()
	_write(TEST_SAVE_PATH, '[meta]\n\nversion=1\ngold=77\nunlocked_characters=["mage", "knight"]\n')
	_check(SaveManager.load_game(), "a version 1 save loads")
	_check(SaveManager.get_gold() == 77, "a version 1 save keeps its gold")
	SaveManager.save_game()
	_check(SaveManager.load_game(), "an upgraded save loads")
	_check(SaveManager.get_gold() == 77, "an upgraded save keeps its gold")


func _write_two_saves() -> void:
	_delete_files()
	SaveManager.reset_progress()
	SaveManager.unlock_character(&"knight")
	SaveManager.add_gold(EARLIER_GOLD)
	SaveManager.add_gold(LATEST_GOLD - EARLIER_GOLD)


func _write(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _delete_files() -> void:
	for path: String in [TEST_SAVE_PATH, BACKUP_PATH, DAMAGED_PATH, UNFINISHED_PATH]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)


func _cleanup() -> void:
	_delete_files()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()


func _finish() -> void:
	if _failures == 0:
		print("TEST_SAVE_SAFETY OK")
	else:
		push_error("TEST_SAVE_SAFETY FAILED: %d issue(s)" % _failures)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_SAVE_SAFETY: " + message)
