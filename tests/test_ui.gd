extends Node3D
## Headless functional test for HUD, level-up screen and upgrade system.

var _level_up: Node = null
var _handled: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	RunManager.start_run()

	var player := Node3D.new()
	player.name = "DummyPlayer"
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)

	var pivot := Node3D.new()
	pivot.name = "WeaponPivot"
	pivot.set_script(load("res://tests/helpers/dummy_pivot.gd"))
	player.add_child(pivot)

	var system := Node.new()
	system.name = "UpgradeSystem"
	system.set_script(load("res://scripts/progression/upgrade_system.gd"))
	add_child(system)

	var hud = load("res://scenes/ui/hud.tscn").instantiate()
	add_child(hud)

	_level_up = load("res://scenes/ui/level_up_screen.tscn").instantiate()
	add_child(_level_up)

	RunManager.leveled_up.connect(_on_leveled_up)

	await get_tree().process_frame
	print("TEST_UI triggering level up")
	RunManager.add_xp(50.0)

	for i in 180:
		await get_tree().process_frame

	print("TEST_UI handled=", _handled, " paused=", get_tree().paused)
	if _handled > 0 and not get_tree().paused:
		print("TEST_UI OK")
	else:
		push_error("TEST_UI FAILED: level-up not fully handled")


func _on_leveled_up(_new_level: int) -> void:
	_handled += 1
	await get_tree().process_frame
	await get_tree().process_frame

	var cards := _level_up.get_node_or_null("Center/Panel/VBox/Cards")
	var pressed := false
	if cards != null:
		for child in cards.get_children():
			if child is Button:
				(child as Button).pressed.emit()
				pressed = true
				break
	if not pressed:
		RunManager.consume_level_up()
