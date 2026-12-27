extends Node
## Drives the 10-minute run schedule and exposes the active wave parameters.

signal wave_started(wave: WaveDefinition, index: int)

const WAVE_DIR := "res://data/waves"

var waves: Array[WaveDefinition] = []
var current_index: int = -1
var current_wave: WaveDefinition = null


func _ready() -> void:
	add_to_group("wave_manager")
	_load_waves()
	RunManager.run_started.connect(_on_run_started)
	_refresh()


func _process(_delta: float) -> void:
	if not RunManager.run_active:
		return
	_refresh()


func _load_waves() -> void:
	waves.clear()
	# list_directory() also works in exported builds, where .tres files are remapped.
	for file_name in ResourceLoader.list_directory(WAVE_DIR):
		if not file_name.ends_with(".tres"):
			continue
		var resource: Resource = load(WAVE_DIR + "/" + file_name)
		if resource is WaveDefinition:
			waves.append(resource as WaveDefinition)

	waves.sort_custom(func(a: WaveDefinition, b: WaveDefinition) -> bool:
		return a.start_time < b.start_time
	)


## Re-evaluates the active wave for the current run time.
func refresh() -> void:
	_refresh()


func _refresh() -> void:
	if waves.is_empty():
		return

	var index := get_wave_index(RunManager.elapsed)
	if index == current_index:
		return

	current_index = index
	current_wave = waves[index]
	wave_started.emit(current_wave, current_index)


func _on_run_started() -> void:
	current_index = -1
	current_wave = null
	_refresh()


func get_wave_index(seconds: float) -> int:
	if waves.is_empty():
		return -1

	var result := 0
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
	if waves.is_empty() or current_index < 0 or current_index + 1 >= waves.size():
		return null
	return waves[current_index + 1]


func time_until_next_wave() -> float:
	var next := get_next_wave()
	if next == null:
		return 0.0
	return maxf(0.0, next.start_time - RunManager.elapsed)
