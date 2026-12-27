extends Node3D
## Headless functional test for the 10-minute wave schedule and spawner binding.

var _failures: int = 0


func _ready() -> void:
	RunManager.start_run()

	var wave_manager: Variant = load("res://scripts/managers/wave_manager.gd").new()
	add_child(wave_manager)
	await get_tree().process_frame

	_expect(wave_manager.waves.size() == 6, "expected 6 waves, got %d" % wave_manager.waves.size())
	_expect(wave_manager.current_index == 0, "expected wave 0 at start, got %d" % wave_manager.current_index)

	var cases := [
		[0.0, 0], [119.9, 0], [120.0, 1], [239.9, 1], [240.0, 2],
		[360.0, 3], [480.0, 4], [599.9, 4], [600.0, 5], [700.0, 5],
	]
	for entry in cases:
		var seconds: float = entry[0]
		var expected: int = entry[1]
		var index: int = int(wave_manager.get_wave_index(seconds))
		_expect(index == expected, "time %.1f -> index %d, expected %d" % [seconds, index, expected])

	var seen: Array[int] = []
	wave_manager.wave_started.connect(
		func(_wave: WaveDefinition, index: int) -> void: seen.append(index)
	)

	RunManager.elapsed = 245.0
	wave_manager.refresh()
	_expect(wave_manager.current_index == 2, "refresh at 245 s -> index %d, expected 2" % wave_manager.current_index)
	_expect(seen.has(2), "wave_started did not fire for wave 2")
	_expect(wave_manager.get_next_wave() != null, "expected a next wave at 245 s")
	_expect(
		is_equal_approx(wave_manager.time_until_next_wave(), 115.0),
		"time_until_next_wave expected 115, got %.2f" % wave_manager.time_until_next_wave()
	)

	var spawner: Node = load("res://scenes/enemies/enemy_spawner.tscn").instantiate()
	add_child(spawner)
	await get_tree().process_frame

	var bound_wave := spawner.get("_wave") as WaveDefinition
	_expect(bound_wave != null, "spawner did not bind to the active wave")
	if bound_wave != null:
		_expect(
			is_equal_approx(bound_wave.spawn_interval, wave_manager.current_wave.spawn_interval),
			"spawner interval does not match the active wave"
		)
		_expect(
			bound_wave.max_alive == wave_manager.current_wave.max_alive,
			"spawner max_alive does not match the active wave"
		)

	RunManager.elapsed = 601.0
	wave_manager.refresh()
	_expect(wave_manager.current_index == 5, "refresh at 601 s -> index %d, expected 5" % wave_manager.current_index)
	_expect(wave_manager.get_next_wave() == null, "expected no next wave at boss time")

	RunManager.run_active = false
	get_tree().paused = false
	spawner.queue_free()
	wave_manager.queue_free()

	if _failures == 0:
		print("TEST_WAVE_MANAGER OK")
	else:
		push_error("TEST_WAVE_MANAGER FAILED (%d checks)" % _failures)


func _expect(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_WAVE_MANAGER: " + message)
