extends Node3D

var _player: Node = null
var _health_events: int = 0
var _dash_events: int = 0


func _ready() -> void:
	_build_world()
	await get_tree().process_frame

	_player = get_tree().get_first_node_in_group("player")
	if _player == null:
		push_error("TEST_PLAYER FAILED: no node in group 'player'")
		return

	_player.connect("health_changed", Callable(self, "_on_health_changed"))
	_player.connect("dash_state_changed", Callable(self, "_on_dash_state_changed"))

	var start_health: float = float(_player.get("health"))
	_player.call("take_damage", 20.0)
	if is_equal_approx(float(_player.get("health")), start_health - 20.0):
		print("TEST_PLAYER damage applied")
	else:
		push_error("TEST_PLAYER FAILED: damage not applied")

	await _check_keyboard()

	_player.call("try_dash")

	var hurt_health: float = _player.get("health")
	_player.call("apply_stat_bonus", &"health_regen", 2.0)
	for i in 120:
		await get_tree().physics_frame
	if not is_equal_approx(float(_player.get("health")), hurt_health + 4.0):
		push_error(
			"TEST_PLAYER FAILED: two seconds should heal 4, health %.1f" % _player.get("health")
		)

	print("TEST_PLAYER health_events=", _health_events, " dash_events=", _dash_events)
	if _health_events > 0 and _dash_events > 0:
		print("TEST_PLAYER OK")
	else:
		push_error("TEST_PLAYER FAILED: signals not emitted")


func _check_keyboard() -> void:
	var directions := {
		KEY_W: Vector3.FORWARD,
		KEY_A: Vector3.LEFT,
		KEY_S: Vector3.BACK,
		KEY_D: Vector3.RIGHT,
	}
	for key: Key in directions:
		_send_key(key, true)
		await get_tree().physics_frame
		await get_tree().physics_frame
		var velocity: Vector3 = _player.get("velocity")
		if velocity.normalized().dot(directions[key]) < 0.99:
			push_error(
				"TEST_PLAYER FAILED: %s does not move the player" % OS.get_keycode_string(key)
			)
			get_tree().quit(1)
		_send_key(key, false)
		await get_tree().physics_frame

	var events_before := _dash_events
	_send_key(KEY_SPACE, true)
	await get_tree().physics_frame
	await get_tree().physics_frame
	_send_key(KEY_SPACE, false)
	if _dash_events == events_before:
		push_error("TEST_PLAYER FAILED: space does not dash")
		get_tree().quit(1)
	else:
		print("TEST_PLAYER keyboard OK")


func _send_key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)


func _build_world() -> void:
	var ground := StaticBody3D.new()
	ground.collision_layer = 1
	ground.collision_mask = 0
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(60, 1, 60)
	shape.shape = box
	shape.position = Vector3(0, -0.5, 0)
	ground.add_child(shape)
	add_child(ground)

	var player = load("res://scenes/player/player.tscn").instantiate()
	add_child(player)

	var camera_rig = load("res://scenes/player/camera_rig.tscn").instantiate()
	add_child(camera_rig)


func _on_health_changed(_current: float, _maximum: float) -> void:
	_health_events += 1


func _on_dash_state_changed(_ready: bool) -> void:
	_dash_events += 1
