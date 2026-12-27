extends Node3D

const MINIMAP_SCENE := preload("res://scenes/ui/minimap.tscn")
const HUD_SCENE := preload("res://scenes/ui/hud.tscn")
const DummyPlayer := preload("res://tests/helpers/dummy_player.gd")
const PLAYER_POSITION := Vector3(500.0, 0.0, -300.0)
const NEAR := Vector3(10.0, 0.0, 0.0)
const FAR := Vector3(0.0, 0.0, -200.0)
const REFRESH_FRAMES := 12

var _failures: Array[String] = []
var _minimap: Minimap = null


func _ready() -> void:
	var player := Node3D.new()
	player.set_script(DummyPlayer)
	add_child(player)
	player.global_position = PLAYER_POSITION
	_minimap = MINIMAP_SCENE.instantiate() as Minimap
	add_child(_minimap)

	_check_projection()
	await _check_markers()
	await _check_hud_layout()
	if _failures.is_empty():
		print("TEST_MINIMAP OK")
	else:
		push_error("TEST_MINIMAP FAILED: " + ", ".join(_failures))


func _check_projection() -> void:
	var center := _minimap.size * 0.5
	var here := _minimap.project(PLAYER_POSITION)
	_expect(here.is_equal_approx(center), "the player is in the middle")
	var right := _minimap.project(PLAYER_POSITION + NEAR)
	_expect(right.x > center.x and is_equal_approx(right.y, center.y), "east is right")
	var top := _minimap.project(PLAYER_POSITION + Vector3.FORWARD * 10.0)
	_expect(top.y < center.y, "away from the camera is up")
	var edge := _minimap.project(PLAYER_POSITION + FAR)
	_expect(edge.distance_to(center) <= center.x, "distant things stay on the map")


func _check_markers() -> void:
	_add_marker(&"enemies", NEAR)
	_add_marker(&"enemies", FAR)
	_add_marker(&"boss", FAR).add_to_group(&"enemies")
	_add_marker(&"pickups", NEAR)
	_add_marker(&"pickups", FAR)
	_add_marker(&"cursed_crystals", FAR).add_to_group(&"pickups")
	await _wait(REFRESH_FRAMES)

	_expect(_minimap.get_marker_count(&"enemies") == 1, "only near enemies are shown")
	_expect(_minimap.get_marker_count(&"boss") == 1, "a boss always shows")
	_expect(_minimap.get_marker_count(&"pickups") == 1, "only near XP is shown")
	_expect(_minimap.get_marker_count(&"cursed_crystals") == 1, "quest crystals always show")


func _check_hud_layout() -> void:
	var hud := HUD_SCENE.instantiate()
	add_child(hud)
	await _wait(2)
	var map := hud.get_node("Minimap") as Control
	var visible_area := get_viewport().get_visible_rect()
	_expect(visible_area.encloses(map.get_global_rect()), "the map fits the screen")
	var touch := (load("res://scenes/ui/touch_controls.tscn") as PackedScene).instantiate()
	add_child(touch)
	await _wait(2)
	var others: Array[Control] = []
	for path: String in ["Root/DashButton", "Root/Joystick"]:
		others.append(touch.get_node(path))
	for path: String in ["PauseButton", "GoldLabel", "KillsLabel", "BossBox", "XPBar"]:
		others.append(hud.get_node(path))
	for other in others:
		var overlaps := map.get_global_rect().intersects(other.get_global_rect())
		_expect(not overlaps, "the map does not cover %s" % other.name)


func _add_marker(group: StringName, offset: Vector3) -> Node3D:
	var marker := Node3D.new()
	marker.add_to_group(group)
	add_child(marker)
	marker.global_position = PLAYER_POSITION + offset
	return marker


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().process_frame


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
