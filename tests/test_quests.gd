extends Node3D

const TEST_SAVE_PATH := "user://test_quests_save.cfg"
const HUD_SCENE := "res://scenes/ui/hud.tscn"
const QUESTS_SCENE := "res://scenes/quests/quests.tscn"
const DUMMY_PLAYER_SCRIPT := preload("res://tests/helpers/dummy_player.gd")
const CRYSTAL_SPAWNER_SCRIPT := preload("res://scripts/quests/cursed_crystal_spawner.gd")

var _hud: CanvasLayer = null
var _quest_ui: Node = null
var _spawner: Node = null
var _crystal_requests: Array[int] = []
var _failures: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_delete_test_save()
	SaveManager.save_path = TEST_SAVE_PATH
	SaveManager.reset_progress()
	QuestManager.stop_run()

	_setup_world()
	_verify_definitions()
	_verify_start()
	await _verify_hud_tracker()
	_verify_challenges()
	_verify_kills_and_crystals()
	_verify_boss()
	await _verify_quest_ui()
	_verify_persistence()
	_verify_abort()

	_cleanup()
	if _failures == 0:
		print("TEST_QUESTS OK quests=14 completed=14 gold=1940 mine=true")
	else:
		push_error("TEST_QUESTS FAILED: %d issue(s)" % _failures)


func _setup_world() -> void:
	var player := DUMMY_PLAYER_SCRIPT.new()
	add_child(player)

	_spawner = CRYSTAL_SPAWNER_SCRIPT.new()
	add_child(_spawner)
	QuestManager.crystals_requested.connect(
		func(count: int) -> void: _crystal_requests.append(count)
	)


func _verify_definitions() -> void:
	_check(QuestManager.get_definitions().size() == 14, "fourteen quest definitions")
	_check(QuestManager.get_main_quests().size() == 7, "seven main quests")
	_check(QuestManager.get_side_quests().size() == 4, "four side quests")
	_check(QuestManager.get_challenges().size() == 3, "three challenges")

	var main_ids: Array[StringName] = []
	for definition in QuestManager.get_main_quests():
		main_ids.append(definition.id)
	var expected_main: Array[StringName] = [
		QuestManager.MAIN_ENTER,
		QuestManager.MAIN_SKELETONS,
		QuestManager.MAIN_CRYSTALS,
		QuestManager.MAIN_BOSS,
		&"mine_boss",
		&"ice_boss",
		&"inferno_boss",
	]
	_check(main_ids == expected_main, "main quest order")

	var challenge_ids: Array[StringName] = []
	for definition in QuestManager.get_challenges():
		challenge_ids.append(definition.id)
	var expected_challenges: Array[StringName] = [
		QuestManager.CHALLENGE_KILLS,
		QuestManager.CHALLENGE_LEVEL,
		QuestManager.CHALLENGE_SURVIVE,
	]
	_check(challenge_ids == expected_challenges, "challenge order")

	_check(
		QuestManager.get_definition(QuestManager.MAIN_SKELETONS).target == 100, "skeleton target"
	)
	_check(QuestManager.get_definition(QuestManager.MAIN_CRYSTALS).target == 3, "crystal target")
	_check(QuestManager.get_definition(QuestManager.MAIN_BOSS).reward_gold == 100, "boss reward")
	_check(not QuestManager.is_mine_unlocked(), "mine starts locked")


func _verify_start() -> void:
	QuestManager.start_run()
	_check(
		QuestManager.get_progress(QuestManager.MAIN_ENTER) == 1,
		"starting a run completes forest entry"
	)
	var active := QuestManager.get_active_main_quest()
	_check(
		active != null and active.id == QuestManager.MAIN_SKELETONS, "skeleton stage becomes active"
	)
	_check(
		QuestManager.get_tracker_text().contains("Skelette 0/100"),
		"tracker shows skeleton progress"
	)

	QuestManager.register_kill(&"goblin")
	_check(
		QuestManager.get_progress(QuestManager.MAIN_SKELETONS) == 0,
		"non-skeleton kills do not advance the main quest"
	)
	_check(
		QuestManager.get_progress(QuestManager.CHALLENGE_KILLS) == 1,
		"all kills advance the kill challenge"
	)


func _verify_hud_tracker() -> void:
	_hud = load(HUD_SCENE).instantiate()
	add_child(_hud)
	await get_tree().process_frame

	var quest_label := _hud.get_node_or_null("QuestLabel") as Label
	_check(
		quest_label != null and quest_label.text.contains("Skelette 0/100"),
		"HUD shows the active quest"
	)


func _verify_challenges() -> void:
	QuestManager.register_level(4)
	_check(
		QuestManager.get_progress(QuestManager.CHALLENGE_LEVEL) == 4,
		"level challenge tracks progress"
	)
	QuestManager.register_level(10)
	_check(
		QuestManager.is_completed(QuestManager.get_definition(QuestManager.CHALLENGE_LEVEL)),
		"level challenge completes"
	)
	_check(SaveManager.get_gold() == 30, "level challenge reward")

	QuestManager.register_survival(120.0)
	_check(
		QuestManager.get_progress(QuestManager.CHALLENGE_SURVIVE) == 120,
		"survival challenge tracks progress"
	)
	QuestManager.register_survival(300.0)
	_check(
		QuestManager.is_completed(QuestManager.get_definition(QuestManager.CHALLENGE_SURVIVE)),
		"survival challenge completes"
	)
	_check(SaveManager.get_gold() == 60, "survival challenge reward")


func _verify_kills_and_crystals() -> void:
	for i in 100:
		QuestManager.register_kill(&"skeleton")

	_check(
		QuestManager.is_completed(QuestManager.get_definition(QuestManager.CHALLENGE_KILLS)),
		"kill challenge completes"
	)
	_check(
		QuestManager.is_completed(QuestManager.get_definition(QuestManager.MAIN_SKELETONS)),
		"skeleton quest completes"
	)
	_check(SaveManager.get_gold() == 115, "kill and skeleton rewards")
	_check(_crystal_requests == [3], "completing skeletons requests three crystals")
	_check(int(_spawner.call("get_spawned_count")) == 3, "spawner creates three crystals")

	var active := QuestManager.get_active_main_quest()
	_check(
		active != null and active.id == QuestManager.MAIN_CRYSTALS, "crystal stage becomes active"
	)

	var crystals := get_tree().get_nodes_in_group("cursed_crystals")
	_check(crystals.size() == 3, "crystals are pickups")
	if not crystals.is_empty():
		crystals[0].call("collect")
	_check(
		QuestManager.get_progress(QuestManager.MAIN_CRYSTALS) == 1,
		"crystal pickup advances the quest"
	)

	QuestManager.register_crystal_collected()
	QuestManager.register_crystal_collected()
	_check(
		QuestManager.is_completed(QuestManager.get_definition(QuestManager.MAIN_CRYSTALS)),
		"crystal quest completes"
	)
	_check(SaveManager.get_gold() == 140, "crystal quest reward")

	active = QuestManager.get_active_main_quest()
	_check(active != null and active.id == QuestManager.MAIN_BOSS, "boss stage becomes active")


func _verify_boss() -> void:
	QuestManager.register_boss_defeated(&"pharaoh")
	_check(
		QuestManager.get_progress(&"desert_boss") == 0, "side quests wait for their predecessor"
	)
	QuestManager.register_boss_defeated(&"wrong_boss")
	_check(
		QuestManager.get_progress(QuestManager.MAIN_BOSS) == 0,
		"wrong boss does not advance the quest"
	)

	QuestManager.register_boss_defeated(&"forest_king")
	_check(
		QuestManager.is_completed(QuestManager.get_definition(QuestManager.MAIN_BOSS)),
		"boss quest completes"
	)
	_check(QuestManager.is_mine_unlocked(), "boss completion unlocks the mine")
	_check(SaveManager.get_gold() == 240, "boss reward")
	var quest_label := _hud.get_node_or_null("QuestLabel") as Label
	_check(quest_label.text.contains("Kristallkönigin"), "HUD tracker names the next boss")
	for boss_id: StringName in [&"crystal_queen", &"frost_dragon", &"hell_lord"]:
		_check(QuestManager.get_active_main_quest().filter == boss_id, "%s is next" % boss_id)
		QuestManager.register_boss_defeated(boss_id)
	_check(SaveManager.get_gold() == 840, "rewards of all bosses")
	for boss_id: StringName in [&"hydra", &"pharaoh", &"vampire_count", &"shadow_lord"]:
		QuestManager.register_boss_defeated(boss_id)
	_check(SaveManager.get_gold() == 1940, "rewards of the second path")
	_check(QuestManager.get_active_main_quest() == null, "main quest chain is complete")
	_check(quest_label.text.contains("abgeschlossen"), "HUD announces the finished main quest")


func _verify_quest_ui() -> void:
	_quest_ui = load(QUESTS_SCENE).instantiate()
	add_child(_quest_ui)
	await get_tree().process_frame

	_check(int(_quest_ui.call("get_quest_card_count")) == 14, "quest UI shows fourteen cards")

	var boss_progress := _quest_ui.call("get_progress_label", QuestManager.MAIN_BOSS) as Label
	_check(
		boss_progress != null and boss_progress.text.contains("Vergessene Mine"),
		"boss card announces the mine"
	)
	var skeleton_status := _quest_ui.call("get_status_label", QuestManager.MAIN_SKELETONS) as Label
	_check(
		skeleton_status != null and skeleton_status.text == "Abgeschlossen",
		"quest UI shows completed status"
	)

	for definition in QuestManager.get_definitions():
		var status := _quest_ui.call("get_status_label", definition.id) as Label
		_check(status != null and status.text == "Abgeschlossen", "all quest cards are completed")

	var mine_label := _quest_ui.call("get_mine_label") as Label
	_check(mine_label != null and mine_label.visible, "quest UI shows the mine unlocked")

	var gold_label := _quest_ui.get_node_or_null("Margin/Root/Header/GoldLabel") as Label
	_check(gold_label != null and gold_label.text == "Gold: 1940", "quest UI shows gold")


func _verify_persistence() -> void:
	QuestManager.stop_run()
	_check(QuestManager.get_tracker_text().is_empty(), "stopping the run clears the tracker")

	SaveManager.load_game()
	_check(
		QuestManager.get_progress(QuestManager.MAIN_SKELETONS) == 100, "skeleton progress persists"
	)
	_check(QuestManager.get_progress(QuestManager.MAIN_CRYSTALS) == 3, "crystal progress persists")
	_check(QuestManager.get_progress(QuestManager.MAIN_BOSS) == 1, "boss progress persists")
	_check(
		QuestManager.get_progress(QuestManager.CHALLENGE_KILLS) == 100, "kill challenge persists"
	)
	_check(
		QuestManager.get_progress(QuestManager.CHALLENGE_LEVEL) == 10, "level challenge persists"
	)
	_check(
		QuestManager.get_progress(QuestManager.CHALLENGE_SURVIVE) == 300,
		"survival challenge persists"
	)
	_check(SaveManager.get_gold() == 1940, "quest rewards persist")
	_check(QuestManager.is_mine_unlocked(), "mine unlock persists")


func _verify_abort() -> void:
	QuestManager.start_run()
	_check(not QuestManager.get_tracker_text().is_empty(), "restarted run tracks the tracker")
	QuestManager.register_boss_defeated(&"forest_king")
	_check(SaveManager.get_gold() == 1940, "completed quests do not reward twice")
	RunManager.start_run()
	RunManager.abort_run()
	_check(QuestManager.get_tracker_text().is_empty(), "aborting a run stops quest tracking")


func _cleanup() -> void:
	QuestManager.stop_run()
	RunManager.abort_run()
	if _spawner != null:
		_spawner.call("clear_crystals")
	for node in [_hud, _quest_ui]:
		if node != null and is_instance_valid(node):
			node.queue_free()
	SaveManager.save_path = SaveManager.DEFAULT_SAVE_PATH
	SaveManager.load_game()
	_delete_test_save()


func _delete_test_save() -> void:
	if FileAccess.file_exists(TEST_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE_PATH))


func _check(condition: bool, message: String) -> void:
	if condition:
		return
	_failures += 1
	push_error("TEST_QUESTS: " + message)
