extends Node3D
## Loads the real game scene and runs it for the smoke-test frame budget.

const TEST_SAVE_PATH := "user://test_game_smoke_save.cfg"


func _ready() -> void:
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()

	var game = load("res://scenes/game/game.tscn").instantiate()
	add_child(game)
	print("TEST_GAME_SMOKE started")

	for i in 180:
		await get_tree().process_frame

	var wave_label := game.get_node_or_null("HUD/WaveLabel") as Label
	if wave_label == null or not wave_label.text.begins_with("Nächste Welle:"):
		_fail("HUD wave label missing or not updated", game)
		return

	var current_wave_label := game.get_node_or_null("HUD/CurrentWaveLabel") as Label
	if current_wave_label == null or not current_wave_label.text.begins_with("Aktuelle Welle:"):
		_fail("HUD current wave label missing or not updated", game)
		return

	var gold_label := game.get_node_or_null("HUD/GoldLabel") as Label
	if gold_label == null or not gold_label.text.begins_with("Gold: +"):
		_fail("HUD gold label missing or not updated", game)
		return

	var quest_label := game.get_node_or_null("HUD/QuestLabel") as Label
	if quest_label == null or not quest_label.text.begins_with("Hauptquest:"):
		_fail("HUD quest label missing or not updated", game)
		return

	var pause_button := game.get_node_or_null("HUD/PauseButton") as Button
	if pause_button == null:
		_fail("HUD pause button missing", game)
		return

	var pause_menu := game.get_node_or_null("PauseMenu") as CanvasLayer
	if pause_menu == null or pause_menu.visible or not pause_menu.is_in_group("pause_menu"):
		_fail("pause menu missing or visible at start", game)
		return

	var quest_text := quest_label.text
	var wave_text := wave_label.text
	var current_text := current_wave_label.text
	var gold_text := gold_label.text
	_cleanup()
	print("TEST_GAME_SMOKE OK wave='", wave_text, "' current='", current_text,
		"' gold='", gold_text, "' quest='", quest_text, "' pause='hidden'")


func _fail(message: String, game: Node) -> void:
	game.queue_free()
	_cleanup()
	push_error("TEST_GAME_SMOKE FAILED: " + message)


func _cleanup() -> void:
	RunManager.abort_run()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))
