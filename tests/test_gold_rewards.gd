extends Node

const TEST_SAVE_PATH := "user://test_gold_rewards.cfg"

var _failures: int = 0


func _ready() -> void:
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()

	_verify_formula()
	_verify_complete_run()

	get_tree().paused = false
	_cleanup()
	_finish()


func _verify_formula() -> void:
	RunManager.start_run()
	RunManager.kills = 0
	RunManager.level = 1
	RunManager.elapsed = 0.0
	_check(RunManager.calculate_gold_reward() == 0, "empty run rewards nothing")

	RunManager.elapsed = 59.9
	_check(RunManager.calculate_gold_reward() == 0, "no minute bonus before 60 s")

	RunManager.elapsed = 60.0
	_check(RunManager.calculate_gold_reward() == 5, "minute bonus")

	RunManager.elapsed = 125.5
	RunManager.kills = 7
	RunManager.level = 3
	_check(RunManager.calculate_gold_reward() == 34, "defeat formula")
	_check(RunManager.calculate_gold_reward(true) == 234, "victory formula adds bonus")

	RunManager.elapsed = 600.0
	RunManager.kills = 50
	RunManager.level = 12
	_check(RunManager.calculate_gold_reward() == 205, "full run formula")
	_check(RunManager.calculate_gold_reward(true) == 405, "full victory formula")

	RunManager.register_kill()
	_check(RunManager.gold == RunManager.calculate_gold_reward(), "HUD preview follows kills")
	RunManager.end_run(false)


func _verify_complete_run() -> void:
	SaveManager.reset_progress()

	var total := (
		SaveManager
		. complete_run(
			{
				"time": 125.5,
				"kills": 7,
				"level": 3,
				"gold": 34,
				"victory": false,
			}
		)
	)
	_check(total == 34, "defeat gold is added to the balance")
	_check(SaveManager.get_gold() == 34, "balance persists")
	var best := SaveManager.get_best_run()
	_check(is_equal_approx(float(best.get("time", 0.0)), 125.5), "defeat becomes the best run")
	_check(int(best.get("gold", 0)) == 34, "best run stores the reward")

	total = (
		SaveManager
		. complete_run(
			{
				"time": 200.0,
				"kills": 10,
				"level": 5,
				"gold": 50,
				"victory": false,
			}
		)
	)
	_check(total == 84, "second reward is added")
	_check(
		is_equal_approx(float(SaveManager.get_best_run().get("time", 0.0)), 200.0),
		"longer run becomes best"
	)

	total = (
		SaveManager
		. complete_run(
			{
				"time": 100.0,
				"kills": 1,
				"level": 2,
				"gold": 10,
				"victory": true,
			}
		)
	)
	_check(total == 94, "victory reward is added")
	_check(bool(SaveManager.get_best_run().get("victory", false)), "victory becomes best run")

	total = (
		SaveManager
		. complete_run(
			{
				"time": 300.0,
				"kills": 99,
				"level": 20,
				"gold": 99,
				"victory": false,
			}
		)
	)
	_check(total == 193, "lower defeat still pays gold")
	_check(
		bool(SaveManager.get_best_run().get("victory", false)),
		"lower defeat cannot replace a victory"
	)

	SaveManager.data.clear()
	_check(SaveManager.load_game(), "saved rewards reload")
	_check(SaveManager.get_gold() == 193, "total gold survives save/load")
	_check(bool(SaveManager.get_best_run().get("victory", false)), "best run survives save/load")

	print(
		"TEST_GOLD_REWARDS total=",
		SaveManager.get_gold(),
		" best_time=",
		SaveManager.get_best_run().get("time", 0.0)
	)


func _cleanup() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _finish() -> void:
	if _failures == 0:
		print("TEST_GOLD_REWARDS OK")
	else:
		push_error("TEST_GOLD_REWARDS FAILED: %d issue(s)" % _failures)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_GOLD_REWARDS: " + message)
