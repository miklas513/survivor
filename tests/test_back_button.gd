extends Node

const TEST_SAVE_PATH := "user://test_back_button.cfg"
const FOREST := &"cursed_forest"
const PLACEHOLDER_SCENE := "res://scenes/main_menu/main_menu.tscn"
const MENU_SCREENS: Array[String] = [
	"res://scenes/haven/haven.tscn",
	"res://scenes/city/city.tscn",
	"res://scenes/barracks/barracks.tscn",
	"res://scenes/market/market.tscn",
	"res://scenes/smithy/smithy.tscn",
	"res://scenes/heroes/heroes.tscn",
	"res://scenes/map_select/map_select.tscn",
	"res://scenes/pets/pets.tscn",
	"res://scenes/quests/quests.tscn",
	"res://scenes/settings/settings.tscn",
	"res://scenes/equipment/equipment.tscn",
]

var _failures: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()
	_check(not get_tree().quit_on_go_back, "the engine does not quit by itself")
	_check(
		get_window().go_back_requested.is_connected(BackNavigation.go_back),
		"the back button of the phone is connected"
	)
	_check_menu_screens()
	_check_boss_treasures()
	_check_main_menu()
	await _check_run()
	await _check_endless_exit("MainMenuButton")
	await _check_endless_exit("RestartButton")
	await _check_normal_exit()
	_cleanup()
	_finish()


func _check_menu_screens() -> void:
	for path in MENU_SCREENS:
		var screen := _open(path)
		var target := BackNavigation.find_target()
		_check(target != null and target.name == &"BackButton", "back leaves %s" % path)
		screen.free()


func _check_boss_treasures() -> void:
	var screen := _open("res://scenes/equipment/equipment.tscn")
	(screen.get_node("%TreasureButton") as Button).pressed.emit()
	var treasures := screen.get_node("%BossTreasures") as Control
	_check(treasures.visible, "the boss treasures open")
	BackNavigation.go_back()
	_check(not treasures.visible, "back closes the boss treasures first")
	screen.free()


func _check_main_menu() -> void:
	var menu := _open("res://scenes/main_menu/main_menu.tscn")
	_check(BackNavigation.find_target() == null, "nothing is left to go back to in the main menu")
	menu.free()


func _check_run() -> void:
	var game := await _start_game()
	var menu := game.get_node("PauseMenu") as CanvasLayer
	get_window().go_back_requested.emit()
	_check(menu.visible and get_tree().paused, "back pauses the run")
	_check(RunManager.run_active, "back keeps the run")
	get_window().go_back_requested.emit()
	_check(not menu.visible and not get_tree().paused, "back again resumes the run")

	RunManager.add_level_share(1.0)
	_check(RunManager.level_up_active, "a level-up is open")
	get_window().go_back_requested.emit()
	_check(RunManager.level_up_active and get_tree().paused, "back does not skip a level-up")
	_check(not menu.visible, "back opens no menu over a level-up")
	RunManager.consume_level_up()

	RunManager.end_run()
	var target := BackNavigation.find_target()
	_check(target != null and target.name == &"HomeButton", "back leaves the result screen")
	await _close(game)


func _check_endless_exit(button_name: String) -> void:
	SaveManager.reset_progress()
	var game := await _start_game()
	RunManager.elapsed = 600.0
	RunManager.kills = 100
	RunManager.end_run(true)
	RunManager.start_endless()
	var gold := SaveManager.get_gold()
	RunManager.elapsed = 720.0
	for i in 10:
		RunManager.register_kill()
	_leave_through(game, button_name)
	_check(not RunManager.run_active, "%s ends the endless run" % button_name)
	_check(SaveManager.get_gold() == gold + 30, "%s pays the new gold once" % button_name)
	_check(SaveManager.get_total_kills() == 110, "%s counts every kill once" % button_name)
	_check(SaveManager.get_endless_record(FOREST) == 720, "%s saves the record" % button_name)
	_check(SaveManager.get_boss_victories() == 1, "%s adds no victory" % button_name)
	await _close(game)


func _check_normal_exit() -> void:
	SaveManager.reset_progress()
	var game := await _start_game()
	RunManager.elapsed = 300.0
	RunManager.register_kill()
	_leave_through(game, "MainMenuButton")
	_check(SaveManager.get_gold() == 0, "leaving a normal run still pays nothing")
	_check(SaveManager.get_total_kills() == 0, "leaving a normal run counts no kills")
	await _close(game)


func _leave_through(game: Node, button_name: String) -> void:
	_put_placeholder_scene()
	var menu := game.get_node("PauseMenu") as CanvasLayer
	menu.call("open")
	(menu.find_child(button_name) as Button).pressed.emit()


func _put_placeholder_scene() -> void:
	var placeholder := Node.new()
	placeholder.scene_file_path = PLACEHOLDER_SCENE
	get_tree().root.add_child(placeholder)
	get_tree().current_scene = placeholder


func _open(path: String) -> Node:
	var screen := (load(path) as PackedScene).instantiate()
	add_child(screen)
	return screen


func _start_game() -> Node:
	var game := _open("res://scenes/game/game.tscn")
	await get_tree().process_frame
	return game


func _close(game: Node) -> void:
	RunManager.abort_run()
	game.free()
	await get_tree().process_frame
	if get_tree().current_scene != self:
		get_tree().current_scene.free()
		get_tree().current_scene = self


func _cleanup() -> void:
	DirAccess.remove_absolute(TEST_SAVE_PATH)
	DirAccess.remove_absolute(TEST_SAVE_PATH + SaveFile.BACKUP_SUFFIX)
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()


func _finish() -> void:
	if _failures == 0:
		print("TEST_BACK_BUTTON OK")
	else:
		push_error("TEST_BACK_BUTTON FAILED: %d issue(s)" % _failures)


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_BACK_BUTTON: " + message)
