extends Node3D

var _failures: Array[String] = []


func _ready() -> void:
	RunManager.start_run()
	var player: Node = load("res://scenes/player/player.tscn").instantiate()
	add_child(player)
	var hud: Node = load("res://scenes/ui/hud.tscn").instantiate()
	add_child(hud)
	var indicator := hud.get_node("DashIndicator") as DashIndicator
	await _wait(3)
	_expect(indicator.is_visible_in_tree(), "the indicator shows without touch controls")
	_expect(indicator.is_ready() and player.get_dash_charge() == 1.0, "the dash starts ready")

	player.try_dash()
	await _wait(3)
	_expect(not indicator.is_ready(), "a dash empties the indicator")
	await _wait(40)
	var half: float = player.get_dash_charge()
	_expect(half > 0.2 and half < 0.8, "the dash charges up: %.2f" % half)
	await _wait(60)
	_expect(indicator.is_ready() and player.get_dash_charge() == 1.0, "the dash is ready again")

	if _failures.is_empty():
		print("TEST_DASH_INDICATOR OK")
	else:
		push_error("TEST_DASH_INDICATOR FAILED: " + ", ".join(_failures))


func _wait(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)
