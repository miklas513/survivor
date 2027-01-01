extends Node

const TEST_MARKER := "user://test_open_session.txt"

var _failures: Array[String] = []
var _lines: Array[String] = []


func _ready() -> void:
	var normal_marker := SessionWatch.marker_path
	_expect(FileAccess.file_exists(normal_marker), "a running game has an open session")
	SessionWatch.marker_path = TEST_MARKER
	SessionWatch.close_session()
	GameLog.line_written.connect(func(line: String) -> void: _lines.append(line))

	SessionWatch.report_unexpected_exit()
	_expect(_lines.is_empty(), "no report after a clean exit")

	RunManager.elapsed = 75.0
	SessionWatch.log_health()
	_expect_line(["health", "run_seconds=75", "map=cursed_forest", "free_mb="])

	SessionWatch.report_unexpected_exit()
	_expect_line(["last session ended unexpectedly", '"run_seconds":75'])

	SessionWatch.notification(NOTIFICATION_APPLICATION_PAUSED)
	_expect(not FileAccess.file_exists(TEST_MARKER), "a kill in the background is no crash")
	SessionWatch.notification(NOTIFICATION_APPLICATION_RESUMED)
	_expect(FileAccess.file_exists(TEST_MARKER), "the session opens again in the foreground")

	SessionWatch.close_session()
	SessionWatch.marker_path = normal_marker
	if _failures.is_empty():
		print("TEST_SESSION_WATCH OK")
	else:
		push_error("TEST_SESSION_WATCH FAILED: " + ", ".join(_failures))
	get_tree().quit(0 if _failures.is_empty() else 1)


func _expect_line(parts: Array[String]) -> void:
	var has_all_parts := func(line: String) -> bool:
		return parts.all(func(part: String) -> bool: return part in line)
	_expect(_lines.any(has_all_parts), "no line with %s in %s" % [parts, _lines])


func _expect(condition: bool, message: String) -> void:
	if not condition:
		_failures.append(message)
