extends Node3D
## Headless test for the run summary: defeat, victory, stats and buttons.

const TEST_SAVE_PATH := "user://test_game_over_save.cfg"

var _screen: CanvasLayer = null
var _failures: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.load_game()
	RunManager.start_run()

	_screen = load("res://scenes/ui/game_over_screen.tscn").instantiate()
	add_child(_screen)
	await get_tree().process_frame

	_check(not _screen.visible, "screen starts hidden")
	_verify_buttons()

	await _verify_defeat()
	await _verify_victory()

	get_tree().paused = false
	_cleanup()
	if _failures == 0:
		print("TEST_GAME_OVER OK")
	else:
		push_error("TEST_GAME_OVER FAILED: %d issue(s)" % _failures)


func _verify_defeat() -> void:
	RunManager.elapsed = 125.5
	for i in 7:
		RunManager.register_kill()
	RunManager.level = 3
	RunManager.end_run(false)
	await get_tree().process_frame

	print("TEST_GAME_OVER defeat title='", _label("Title"), "' achievements='", _label("StatsBox/AchievementsLabel"), "'")
	_check(_screen.visible, "screen is visible after defeat")
	_check(_label("Title") == "Du bist gefallen", "defeat title")
	_check(_label("Subtitle") == "Dein Run ist vorbei.", "defeat subtitle")
	_check(_label("StatsBox/TimeLabel") == "Zeit: 02:05", "defeat time")
	_check(_label("StatsBox/KillsLabel") == "Kills: 7", "defeat kills")
	_check(_label("StatsBox/LevelLabel") == "Level: 3", "defeat level")
	_check(_label("StatsBox/GoldLabel") == "Gold: +34", "defeat gold reward")
	_check(_label("StatsBox/TotalGoldLabel") == "Bestand: 34", "defeat total gold")
	_check(_label("StatsBox/AchievementsLabel").contains("Erster Kill"), "defeat achievement")
	_check(SaveManager.is_achievement_unlocked("Erster Kill"), "defeat achievement persists")
	var best := SaveManager.get_best_run()
	_check(is_equal_approx(float(best.get("time", 0.0)), 125.5), "defeat is stored as best run")
	_check(int(best.get("kills", 0)) == 7, "best run kills")
	_check(int(best.get("gold", 0)) == 34, "best run gold reward")
	_check(not bool(best.get("victory", false)), "best run is a defeat")


func _verify_victory() -> void:
	RunManager.start_run()
	RunManager.elapsed = 600.0
	for i in 50:
		RunManager.register_kill()
	RunManager.level = 12
	RunManager.end_run(true)
	await get_tree().process_frame

	print("TEST_GAME_OVER victory title='", _label("Title"), "' achievements='", _label("StatsBox/AchievementsLabel"), "'")
	_check(_screen.visible, "screen is visible after victory")
	_check(_label("Title") == "Sieg!", "victory title")
	_check(_label("Subtitle") == "Der Waldkönig ist gefallen.", "victory subtitle")
	_check(_label("StatsBox/TimeLabel") == "Zeit: 10:00", "victory time")
	_check(_label("StatsBox/KillsLabel") == "Kills: 50", "victory kills")
	_check(_label("StatsBox/LevelLabel") == "Level: 12", "victory level")
	_check(_label("StatsBox/GoldLabel") == "Gold: +255", "victory gold reward")
	_check(_label("StatsBox/TotalGoldLabel") == "Bestand: 289", "victory total gold")
	var achievements := _label("StatsBox/AchievementsLabel")
	_check(achievements.contains("50 Kills"), "victory 50-kill achievement")
	_check(achievements.contains("5 Minuten überlebt"), "victory survival achievement")
	_check(achievements.contains("Waldkönig besiegt"), "victory boss achievement")
	_check(SaveManager.is_achievement_unlocked("50 Kills"), "victory 50-kill achievement persists")
	_check(SaveManager.is_achievement_unlocked("5 Minuten überlebt"), "victory survival achievement persists")
	_check(SaveManager.is_achievement_unlocked("Waldkönig besiegt"), "victory boss achievement persists")
	_check(SaveManager.get_unlocked_achievements().size() == 4, "achievements are stored without duplicates")
	var best := SaveManager.get_best_run()
	_check(bool(best.get("victory", false)), "victory is stored as best run")
	_check(is_equal_approx(float(best.get("time", 0.0)), 600.0), "victory best-run time")
	_check(int(best.get("kills", 0)) == 50, "victory best-run kills")
	_check(int(best.get("gold", 0)) == 255, "victory best-run gold")


func _verify_buttons() -> void:
	var next_run := _screen.get_node_or_null("Center/Panel/VBox/NextRunButton") as Button
	var home := _screen.get_node_or_null("Center/Panel/VBox/HomeButton") as Button
	_check(next_run != null and next_run.text == "Nächster Run", "next-run button")
	_check(home != null and home.text == "Zur Heimatbasis", "home button")
	_check(home != null and not home.disabled, "home button is enabled")
	_check(home != null and home.pressed.get_connections().size() > 0, "home button is connected")
	var hint := _screen.get_node_or_null("Center/Panel/VBox/HomeHint") as Label
	_check(hint != null and hint.text.contains("permanente Verbesserungen"), "home hint exists")


func _cleanup() -> void:
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _label(path: String) -> String:
	var node := _screen.get_node_or_null("Center/Panel/VBox/" + path) as Label
	return node.text if node != null else ""


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_GAME_OVER: " + message)
