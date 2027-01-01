extends Node

signal wave_started(wave: WaveDefinition, index: int)
signal rest_started

@export_dir var wave_directory: String = "res://data/waves"

var waves: Array[WaveDefinition] = []
var current_index: int = -1
var current_wave: WaveDefinition = null

var _was_resting: bool = false


func _ready() -> void:
	add_to_group("wave_manager")
	_load_waves()
	RunManager.run_started.connect(_on_run_started)
	if RunManager.run_active:
		_refresh()


func _process(_delta: float) -> void:
	if not RunManager.run_active:
		return
	_refresh()


func _load_waves() -> void:
	waves.assign(ResourceDirectory.load_of_type(wave_directory, WaveDefinition))
	waves.sort_custom(
		func(a: WaveDefinition, b: WaveDefinition) -> bool: return a.start_time < b.start_time
	)


func refresh() -> void:
	_refresh()


func _refresh() -> void:
	if waves.is_empty():
		return

	var index := get_wave_index(RunManager.elapsed)
	if index != current_index:
		current_index = index
		current_wave = waves[index]
		wave_started.emit(current_wave, current_index)
	_notice_rest()


func _notice_rest() -> void:
	var resting := is_resting()
	if resting and not _was_resting:
		rest_started.emit()
	_was_resting = resting


func is_resting() -> bool:
	var next := get_next_wave()
	if next == null:
		return false
	return current_wave == null or time_until_next_wave() < current_wave.rest_seconds


func _on_run_started() -> void:
	current_index = -1
	current_wave = null
	_was_resting = false
	_refresh()


func get_wave_index(seconds: float) -> int:
	var result := -1
	for i in waves.size():
		if seconds >= waves[i].start_time:
			result = i
		else:
			break
	return result


func get_wave_for_time(seconds: float) -> WaveDefinition:
	var index := get_wave_index(seconds)
	if index < 0:
		return null
	return waves[index]


func get_next_wave() -> WaveDefinition:
	if current_index + 1 >= waves.size():
		return null
	return waves[current_index + 1]


func time_until_next_wave() -> float:
	var next := get_next_wave()
	if next == null:
		return 0.0
	return maxf(0.0, next.start_time - RunManager.elapsed)
