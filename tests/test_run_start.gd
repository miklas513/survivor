extends Node

const TEST_SAVE := "user://test_run_start.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const MINIBOSS_TIME := 500.0
const BOSS_TIME := 700.0

var _failures: Array[String] = []


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	for previous_time: float in [MINIBOSS_TIME, BOSS_TIME]:
		await _check_start_after(previous_time, RunManager.end_run)
		await _check_start_after(previous_time, RunManager.abort_run)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	if _failures.is_empty():
		print("TEST_RUN_START OK")
	else:
		push_error("TEST_RUN_START FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _check_start_after(previous_time: float, finish_run: Callable) -> void:
	RunManager.start_run()
	RunManager.elapsed = previous_time
	finish_run.call()
	var game := GAME_SCENE.instantiate()
	add_child(game)
	for i in 3:
		await get_tree().physics_frame
	var bosses := get_tree().get_nodes_in_group("boss").size()
	var case := "%s after %d s" % [finish_run.get_method(), previous_time]
	_expect(bosses == 0, "%d bosses at the start, %s" % [bosses, case])
	_expect(game.get_node("WaveManager").get("current_index") == 0, "first wave, %s" % case)
	RunManager.abort_run()
	game.free()


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
