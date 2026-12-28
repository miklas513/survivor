extends Node

const TEST_SAVE := "user://test_game_log.cfg"
const GAME_SCENE := preload("res://scenes/game/game.tscn")
const MINIBOSS_TIME := 481.0
const BOSS_TIME := 601.0

var _failures: Array[String] = []
var _lines: Array[String] = []


func _ready() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset_progress()
	GameLog.line_written.connect(func(line: String) -> void: _lines.append(line))
	var game := GAME_SCENE.instantiate()
	add_child(game)
	await get_tree().physics_frame
	_expect_line(["run started", "map=cursed_forest", "hero=mage", "difficulty=normal"])
	_expect_line(["upgrade", "id=magic_bolt", "level=1"])
	await _jump_to(MINIBOSS_TIME)
	_expect_line(["[08:01]", "mini-boss spawned", "id=%s" % RunManager.map.miniboss_id])
	await _jump_to(BOSS_TIME)
	_expect_line(["[10:01]", "boss spawned", "id=%s" % RunManager.map.boss_id])
	RunManager.end_run()
	_expect_line(["run lost", "time=601", "kills=0"])
	RunManager.start_run()
	RunManager.abort_run()
	_expect_line(["run aborted"])
	RunManager.start_run()
	RunManager.end_run(true)
	_expect_line(["run won"])
	get_tree().paused = false
	game.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))
	_expect(
		ProjectSettings.get_setting("debug/file_logging/enable_file_logging"), "log file on phones"
	)
	if _failures.is_empty():
		print("TEST_GAME_LOG OK")
	else:
		push_error("TEST_GAME_LOG FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _jump_to(seconds: float) -> void:
	RunManager.elapsed = seconds
	for i in 3:
		await get_tree().process_frame


func _expect_line(parts: Array[String]) -> void:
	var has_all_parts := func(line: String) -> bool:
		return parts.all(func(part: String) -> bool: return part in line)
	_expect(_lines.any(has_all_parts), "no line with %s" % [parts])


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
