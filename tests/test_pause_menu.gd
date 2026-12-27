extends Node

const MAIN_MENU_SCENE := "res://scenes/main_menu/main_menu.tscn"
const GAME_SCENE := "res://scenes/game/game.tscn"

var _menu: CanvasLayer = null
var _hud: CanvasLayer = null
var _touch: CanvasLayer = null
var _failures: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	RunManager.start_run()

	var player := Node3D.new()
	player.name = "DummyPlayer"
	player.set_script(load("res://tests/helpers/dummy_player.gd"))
	add_child(player)

	_hud = load("res://scenes/ui/hud.tscn").instantiate()
	add_child(_hud)
	_touch = load("res://scenes/ui/touch_controls.tscn").instantiate()
	_touch.set_process(false)
	add_child(_touch)
	_menu = load("res://scenes/ui/pause_menu.tscn").instantiate()
	add_child(_menu)

	await get_tree().process_frame

	_verify_initial_state()
	_verify_pause_button()
	_verify_blocked_while_paused()
	_verify_buttons()
	_verify_upgrade_overview()

	_cleanup()
	if _failures == 0:
		print("TEST_PAUSE_MENU OK paused=true")
	else:
		push_error("TEST_PAUSE_MENU FAILED: %d issue(s)" % _failures)


func _verify_initial_state() -> void:
	_check(_menu.visible == false, "pause menu starts hidden")
	_check(not get_tree().paused, "tree starts unpaused")
	_check(RunManager.run_active, "run is active")
	_check(_menu.is_in_group("pause_menu"), "pause menu is in its group")


func _verify_pause_button() -> void:
	var button := _hud.get_node_or_null("PauseButton") as Button
	_check(button != null, "HUD pause button exists")
	_check(button != null and button.text == "II", "HUD pause button label")
	_check(
		button != null and button.pressed.get_connections().size() > 0,
		"HUD pause button is connected"
	)
	_touch.set("joystick_output", Vector2(1.0, 0.0))
	if button != null:
		button.pressed.emit()
	_check(_menu.visible, "pause button opens the menu")
	_check(get_tree().paused, "pause button pauses the tree")
	_check(_touch.get("joystick_output") == Vector2.ZERO, "pause releases the touch joystick")

	_menu.call("toggle")
	_check(not _menu.visible, "toggle closes the menu")
	_check(not get_tree().paused, "closing resumes the tree")


func _verify_blocked_while_paused() -> void:
	get_tree().paused = true
	_menu.call("open")
	_check(not _menu.visible, "menu does not open while another overlay pauses")
	_check(get_tree().paused, "blocked open keeps the tree paused")
	get_tree().paused = false


func _verify_buttons() -> void:
	_menu.call("open")
	_check(_menu.visible, "menu opens for button checks")

	var resume := _menu.get_node_or_null("Center/Columns/Panel/VBox/Buttons/ResumeButton") as Button
	var restart := (
		_menu.get_node_or_null("Center/Columns/Panel/VBox/Buttons/RestartButton") as Button
	)
	var main_menu := (
		_menu.get_node_or_null("Center/Columns/Panel/VBox/Buttons/MainMenuButton") as Button
	)
	var hint := _menu.get_node_or_null("Center/Columns/Panel/VBox/Hint") as Label

	_check(resume != null and resume.text == "Fortsetzen", "resume button label")
	_check(restart != null and restart.text == "Neustart", "restart button label")
	_check(main_menu != null and main_menu.text == "Hauptmenü", "main menu button label")
	_check(
		resume != null and resume.pressed.get_connections().size() > 0, "resume button is connected"
	)
	_check(
		restart != null and restart.pressed.get_connections().size() > 0,
		"restart button is connected"
	)
	_check(
		main_menu != null and main_menu.pressed.get_connections().size() > 0,
		"main menu button is connected"
	)
	_check(hint != null and "Fortsetzen" in hint.text, "resume hint exists")
	_check(ResourceLoader.exists(MAIN_MENU_SCENE), "main menu scene exists")
	_check(ResourceLoader.exists(GAME_SCENE), "game scene exists")

	_menu.call("close")
	_check(not _menu.visible, "menu closes")
	_check(not get_tree().paused, "closing resumes the run")


func _verify_upgrade_overview() -> void:
	var overview := _menu.get_node("%UpgradeOverview") as UpgradeOverview
	_menu.call("open")
	_check(not overview.is_visible_in_tree(), "no overview without an upgrade system")
	_menu.call("close")

	var saved_data := SaveManager.data.duplicate(true)
	SaveManager.data["discovered"] = []
	var system := Node.new()
	system.set_script(load("res://scripts/progression/upgrade_system.gd"))
	add_child(system)
	for id: StringName in [&"fireball", &"magic_bolt", &"meteor_strike", &"poison_nova"]:
		system.grant(id)
	for i in 5:
		system.grant(&"vitality")
	for i in 2:
		system.grant(&"arcane_power")
	_menu.call("open")
	var rows := overview.get_row_texts(UpgradeDefinition.PASSIVE)
	var weapons := overview.get_row_texts(UpgradeDefinition.WEAPON)
	_check(overview.is_visible_in_tree(), "overview is visible in the pause menu")
	_check(
		rows.size() + weapons.size() == system.definitions.size(), "every upgrade is listed once"
	)
	_check(rows[0] == "Vitality | Stufe 5/5 | Maximum", "full upgrade first: %s" % rows[0])
	_check(rows[1] == "Arcane Power | Stufe 2/5 | noch 3", "picked upgrade next: %s" % rows[1])
	_check(rows[2] == "??? | Stufe 0/5 | noch 5", "unknown upgrades last: %s" % rows[2])
	_check("Stufe 1/5 | noch 4" in weapons[3], "picked weapon can grow: %s" % weapons[3])
	_check(weapons[4] == "??? | Stufe 0/5 | kein Platz", "weapon slots are full: %s" % weapons[4])
	var summary := "11 gewählt · noch 29 wählbar"
	_check(overview.get_summary() == summary, "summary: %s" % overview.get_summary())
	_menu.call("close")

	SaveManager.discover(&"titan_slash")
	SaveManager.discover(&"sword_slash")
	_menu.call("open")
	rows = overview.get_row_texts(UpgradeDefinition.PASSIVE)
	weapons = overview.get_row_texts(UpgradeDefinition.WEAPON)
	_check(rows[0].begins_with("Vitality | + |"), "known pair is shown: %s" % rows[0])
	_check(weapons[4].begins_with("Sword Slash | + |"), "found weapon is named: %s" % weapons[4])
	_menu.call("close")
	system.free()
	SaveManager.data = saved_data
	SaveManager.save_game()


func _cleanup() -> void:
	get_tree().paused = false
	RunManager.abort_run()
	_check(not RunManager.run_active, "abort_run stops the run")


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_PAUSE_MENU: " + message)
