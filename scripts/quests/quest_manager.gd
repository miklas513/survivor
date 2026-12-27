extends Node
## Autoload "QuestManager": persistent forest main quest and three challenges.

signal quests_changed
signal quest_progressed(id: StringName, current: int, target: int)
signal quest_completed(id: StringName)
signal crystals_requested(count: int)

const QUEST_DIR := "res://data/quests"

const CATEGORY_MAIN := &"main"
const CATEGORY_CHALLENGE := &"challenge"

const OBJECTIVE_ENTER_FOREST := &"enter_forest"
const OBJECTIVE_KILL_ENEMY := &"kill_enemy"
const OBJECTIVE_COLLECT_CRYSTAL := &"collect_crystal"
const OBJECTIVE_DEFEAT_BOSS := &"defeat_boss"
const OBJECTIVE_REACH_LEVEL := &"reach_level"
const OBJECTIVE_SURVIVE_TIME := &"survive_time"

const MAIN_ENTER := &"forest_enter"
const MAIN_SKELETONS := &"forest_skeletons"
const MAIN_CRYSTALS := &"forest_crystals"
const MAIN_BOSS := &"forest_boss"
const CHALLENGE_KILLS := &"challenge_kills"
const CHALLENGE_LEVEL := &"challenge_level"
const CHALLENGE_SURVIVE := &"challenge_survive"

var _definitions: Array[QuestDefinition] = []
var _tracking: bool = false
var _dirty: bool = false


func _ready() -> void:
	_load_definitions()
	RunManager.level_changed.connect(_on_level_changed)
	RunManager.elapsed_changed.connect(_on_elapsed_changed)
	RunManager.run_ended.connect(_on_run_finished)
	RunManager.run_won.connect(_on_run_finished)
	RunManager.run_aborted.connect(_on_run_aborted)


func get_definitions() -> Array[QuestDefinition]:
	var result: Array[QuestDefinition] = []
	result.assign(_definitions)
	return result


func get_definition(id: StringName) -> QuestDefinition:
	for definition in _definitions:
		if definition.id == id:
			return definition
	return null


func get_main_quests() -> Array[QuestDefinition]:
	var result: Array[QuestDefinition] = []
	for definition in _definitions:
		if definition.category == CATEGORY_MAIN:
			result.append(definition)
	return result


func get_challenges() -> Array[QuestDefinition]:
	var result: Array[QuestDefinition] = []
	for definition in _definitions:
		if definition.category == CATEGORY_CHALLENGE:
			result.append(definition)
	return result


func get_active_main_quest() -> QuestDefinition:
	for definition in get_main_quests():
		if not is_completed(definition):
			return definition
	return null


func get_progress(id: StringName) -> int:
	return SaveManager.get_quest_progress(id)


func is_completed(definition: QuestDefinition) -> bool:
	return definition != null and get_progress(definition.id) >= definition.target


func is_active(definition: QuestDefinition) -> bool:
	if definition == null or is_completed(definition):
		return false
	if definition.category == CATEGORY_MAIN:
		return get_active_main_quest() == definition
	return true


func is_mine_unlocked() -> bool:
	return is_completed(get_definition(MAIN_BOSS))


func start_run() -> void:
	_tracking = true
	_advance_to(MAIN_ENTER, 1)
	_refresh_crystals()
	quests_changed.emit()


func stop_run() -> void:
	_flush()
	_tracking = false
	quests_changed.emit()


func register_kill(enemy_id: StringName) -> void:
	if not _tracking:
		return

	_add_progress(CHALLENGE_KILLS, 1)
	var active := get_active_main_quest()
	if active == null or active.objective != OBJECTIVE_KILL_ENEMY:
		return
	if not active.filter.is_empty() and active.filter != enemy_id:
		return
	_add_progress(active.id, 1)


func register_crystal_collected() -> void:
	if not _tracking:
		return
	var active := get_active_main_quest()
	if active == null or active.objective != OBJECTIVE_COLLECT_CRYSTAL:
		return
	_add_progress(active.id, 1)


func register_boss_defeated(boss_id: StringName) -> void:
	if not _tracking:
		return
	var active := get_active_main_quest()
	if active == null or active.objective != OBJECTIVE_DEFEAT_BOSS:
		return
	if not active.filter.is_empty() and active.filter != boss_id:
		return
	_add_progress(active.id, 1)


func register_level(level: int) -> void:
	if not _tracking:
		return
	_advance_challenge(CHALLENGE_LEVEL, level)


func register_survival(seconds: float) -> void:
	if not _tracking:
		return
	_advance_challenge(CHALLENGE_SURVIVE, int(seconds))


func get_progress_text(definition: QuestDefinition) -> String:
	if definition == null:
		return ""

	if is_completed(definition):
		if definition.id == MAIN_BOSS:
			return "Abgeschlossen · Vergessene Mine freigeschaltet"
		return "Abgeschlossen"

	if definition.category == CATEGORY_MAIN and get_active_main_quest() != definition:
		return "Noch nicht verfügbar"

	var current := get_progress(definition.id)
	var target := definition.target
	match definition.objective:
		OBJECTIVE_ENTER_FOREST:
			return "Betritt den Verfluchten Wald"
		OBJECTIVE_KILL_ENEMY:
			var label := "Gegner"
			if definition.filter == &"skeleton":
				label = "Skelette"
			return "%s: %d / %d" % [label, current, target]
		OBJECTIVE_COLLECT_CRYSTAL:
			return "Verfluchte Kristalle: %d / %d" % [current, target]
		OBJECTIVE_DEFEAT_BOSS:
			return "Waldkönig: %d / %d" % [current, target]
		OBJECTIVE_REACH_LEVEL:
			return "Level: %d / %d" % [current, target]
		OBJECTIVE_SURVIVE_TIME:
			return "Überlebt: %s / %s" % [_format_time(current), _format_time(target)]
	return "%d / %d" % [current, target]


func get_status_text(definition: QuestDefinition) -> String:
	if definition == null:
		return ""
	if is_completed(definition):
		return "Abgeschlossen"
	if definition.category == CATEGORY_MAIN:
		return "Aktiv" if get_active_main_quest() == definition else "Wartet auf vorherigen Schritt"
	return "Herausforderung"


func get_tracker_text() -> String:
	if not _tracking:
		return ""

	var active := get_active_main_quest()
	if active == null:
		if is_mine_unlocked():
			return "Hauptquest abgeschlossen · Vergessene Mine freigeschaltet"
		return ""

	var current := get_progress(active.id)
	match active.objective:
		OBJECTIVE_ENTER_FOREST:
			return "Hauptquest: Betritt den Verfluchten Wald"
		OBJECTIVE_KILL_ENEMY:
			return "Hauptquest: Skelette %d/%d" % [current, active.target]
		OBJECTIVE_COLLECT_CRYSTAL:
			return "Hauptquest: Verfluchte Kristalle %d/%d" % [current, active.target]
		OBJECTIVE_DEFEAT_BOSS:
			return "Hauptquest: Besiege den Waldkönig"
	return "Hauptquest: " + get_progress_text(active)


func _load_definitions() -> void:
	_definitions.clear()
	# list_directory() also works in exported builds, where .tres files are remapped.
	var files := ResourceLoader.list_directory(QUEST_DIR)
	files.sort()
	for file in files:
		if not file.ends_with(".tres"):
			continue
		var resource := load(QUEST_DIR.path_join(file))
		if resource is QuestDefinition:
			_definitions.append(resource)

	_definitions.sort_custom(func(a: QuestDefinition, b: QuestDefinition) -> bool:
		if a.sort_order != b.sort_order:
			return a.sort_order < b.sort_order
		return String(a.id) < String(b.id)
	)


func _add_progress(id: StringName, amount: int) -> void:
	var definition := get_definition(id)
	if definition == null or is_completed(definition) or amount <= 0:
		return
	_advance_to(id, get_progress(id) + amount)


func _advance_challenge(id: StringName, value: int) -> void:
	var definition := get_definition(id)
	if definition == null or is_completed(definition):
		return
	_advance_to(id, maxi(get_progress(id), value))


func _advance_to(id: StringName, value: int) -> void:
	var definition := get_definition(id)
	if definition == null:
		return

	var current := get_progress(id)
	var next_value := mini(definition.target, maxi(current, value))
	if next_value <= current:
		return

	SaveManager.set_quest_progress(id, next_value, false)
	_dirty = true
	quest_progressed.emit(id, next_value, definition.target)

	if next_value >= definition.target:
		if definition.reward_gold > 0:
			SaveManager.add_gold(definition.reward_gold)
			_dirty = false
		quest_completed.emit(id)
		if id == MAIN_SKELETONS:
			_refresh_crystals()

	quests_changed.emit()


func _refresh_crystals() -> void:
	if not _tracking:
		return
	var active := get_active_main_quest()
	if active == null or active.objective != OBJECTIVE_COLLECT_CRYSTAL:
		return
	var remaining := active.target - get_progress(active.id)
	if remaining > 0:
		crystals_requested.emit(remaining)


func _flush() -> void:
	if not _dirty:
		return
	_dirty = false
	SaveManager.save_game()


func _on_level_changed(level: int) -> void:
	register_level(level)


func _on_elapsed_changed(seconds: float) -> void:
	register_survival(seconds)


func _on_run_finished(_stats: Dictionary) -> void:
	stop_run()


func _on_run_aborted() -> void:
	stop_run()


func _format_time(seconds: int) -> String:
	var safe := maxi(0, seconds)
	return "%02d:%02d" % [safe / 60, safe % 60]
