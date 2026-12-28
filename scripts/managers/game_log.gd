extends Node

signal line_written(line: String)

const SECONDS_PER_MINUTE := 60
const RUN_STATS: Array[String] = ["time", "level", "kills", "gold"]


func _ready() -> void:
	RunManager.run_started.connect(_on_run_started)
	RunManager.run_won.connect(_on_run_finished.bind("run won"))
	RunManager.run_ended.connect(_on_run_finished.bind("run lost"))
	RunManager.run_aborted.connect(write.bind("run aborted"))
	RunManager.endless_started.connect(write.bind("endless mode started"))
	write(
		"game opened",
		{"system": OS.get_name(), "device": OS.get_model_name(), "debug": OS.is_debug_build()}
	)


func write(event: String, details: Dictionary = {}) -> void:
	var line := "%s %s" % [_run_time(), event]
	for key: String in details:
		line += " %s=%s" % [key, details[key]]
	print(line)
	line_written.emit(line)


func _run_time() -> String:
	var seconds := int(RunManager.elapsed)
	return (
		"[%02d:%02d]" % [floori(seconds / float(SECONDS_PER_MINUTE)), seconds % SECONDS_PER_MINUTE]
	)


func _on_run_started() -> void:
	write(
		"run started",
		{
			"map": RunManager.map.id,
			"hero": SaveManager.get_selected_character(),
			"difficulty": RunManager.difficulty.id,
		}
	)


func _on_run_finished(stats: Dictionary, event: String) -> void:
	var details := {}
	for stat in RUN_STATS:
		details[stat] = int(stats.get(stat, 0))
	write(event, details)
