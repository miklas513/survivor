extends Node3D
## Headless functional test for the player scene.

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

	_player.call("try_dash")

	for i in 120:
		await get_tree().physics_frame

	print("TEST_PLAYER health_events=", _health_events, " dash_events=", _dash_events)
	if _health_events > 0 and _dash_events > 0:
		print("TEST_PLAYER OK")
	else:
		push_error("TEST_PLAYER FAILED: signals not emitted")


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
