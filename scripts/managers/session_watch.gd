extends Node

const HEALTH_INTERVAL := 30.0
const BYTES_PER_MEGABYTE := 1048576.0

var marker_path := "user://open_session.txt"

var _health_timer := Timer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	report_unexpected_exit()
	open_session()
	_health_timer.timeout.connect(log_health)
	add_child(_health_timer)
	_health_timer.start(HEALTH_INTERVAL)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			GameLog.write("game in background")
			close_session()
		NOTIFICATION_APPLICATION_RESUMED:
			GameLog.write("game in foreground")
			open_session()


func _exit_tree() -> void:
	close_session()


func report_unexpected_exit() -> void:
	if not FileAccess.file_exists(marker_path):
		return
	var last_state := FileAccess.get_file_as_string(marker_path)
	GameLog.write("last session ended unexpectedly", {"last_state": last_state})
	ErrorReporter.report_unexpected_exit(last_state)


func open_session() -> void:
	_save_state(get_health())


func close_session() -> void:
	if FileAccess.file_exists(marker_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(marker_path))


func log_health() -> void:
	var health := get_health()
	GameLog.write("health", health)
	_save_state(health)


func get_health() -> Dictionary:
	return {
		"run_active": RunManager.run_active,
		"run_seconds": int(RunManager.elapsed),
		"map": RunManager.map.id,
		"fps": int(Performance.get_monitor(Performance.TIME_FPS)),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"video_mb": _to_megabytes(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)),
		"free_mb": _to_megabytes(OS.get_memory_info()["available"]),
	}


func _save_state(health: Dictionary) -> void:
	var file := FileAccess.open(marker_path, FileAccess.WRITE)
	if file == null:
		push_error("SessionWatch: cannot write %s" % marker_path)
		return
	file.store_string(JSON.stringify(health))


func _to_megabytes(bytes: float) -> int:
	return int(bytes / BYTES_PER_MEGABYTE)
