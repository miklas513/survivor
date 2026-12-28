extends Node

signal quests_changed
signal quest_progressed(id: StringName, current: int, target: int)
signal quest_completed(id: StringName)
signal crystals_requested(count: int)

const QUEST_DIR := "res://data/quests"

const CATEGORY_MAIN := &"main"
const CATEGORY_SIDE := &"side"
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
	RunManager.endless_started.connect(start_run)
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
	return _definitions_in_category(CATEGORY_MAIN)


func get_side_quests() -> Array[QuestDefinition]:
	return _definitions_in_category(CATEGORY_SIDE)


func get_challenges() -> Array[QuestDefinition]:
	return _definitions_in_category(CATEGORY_CHALLENGE)


func _definitions_in_category(category: StringName) -> Array[QuestDefinition]:
	return _definitions.filter(
		func(definition: QuestDefinition) -> bool: return definition.category == category
	)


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
	return (
		definition.prerequisite.is_empty() or is_completed(get_definition(definition.prerequisite))
	)


func is_mine_unlocked() -> bool:
	return is_completed(get_definition(MAIN_BOSS))


func is_boss_defeated(boss_id: StringName) -> bool:
	for definition in get_definitions():
		if definition.objective == OBJECTIVE_DEFEAT_BOSS and definition.filter == boss_id:
			return is_completed(definition)
	return false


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
	_progress_active_main_quest(OBJECTIVE_KILL_ENEMY, enemy_id)


func register_crystal_collected() -> void:
	if _tracking:
		_progress_active_main_quest(OBJECTIVE_COLLECT_CRYSTAL)


func register_boss_defeated(boss_id: StringName) -> void:
	if _tracking:
		_progress_active_main_quest(OBJECTIVE_DEFEAT_BOSS, boss_id)
		_progress_side_quests(boss_id)


func _progress_active_main_quest(objective: StringName, subject_id: StringName = &"") -> void:
	var active := get_active_main_quest()
	if active == null or active.objective != objective:
		return
	if not active.filter.is_empty() and active.filter != subject_id:
		return
	_add_progress(active.id, 1)


func _progress_side_quests(boss_id: StringName) -> void:
	for definition in get_side_quests():
		if definition.filter == boss_id and is_active(definition):
			_add_progress(definition.id, 1)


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
		if definition.unlocked_map_name.is_empty():
			return "Abgeschlossen"
		return "Abgeschlossen · %s freigeschaltet" % definition.unlocked_map_name

	if not is_active(definition):
		return "Noch nicht verfügbar"

	return _objective_progress_text(definition)


func _objective_progress_text(definition: QuestDefinition) -> String:
	var current := get_progress(definition.id)
	var target := definition.target
	match definition.objective:
		OBJECTIVE_ENTER_FOREST:
			return "Betritt den Verfluchten Wald"
		OBJECTIVE_KILL_ENEMY:
			var label := "Gegner" if definition.target_name.is_empty() else definition.target_name
			return "%s: %d / %d" % [label, current, target]
		OBJECTIVE_COLLECT_CRYSTAL:
			return "Verfluchte Kristalle: %d / %d" % [current, target]
		OBJECTIVE_DEFEAT_BOSS:
			return "%s: %d / %d" % [definition.target_name, current, target]
		OBJECTIVE_REACH_LEVEL:
			return "Level: %d / %d" % [current, target]
		OBJECTIVE_SURVIVE_TIME:
			return (
				"Überlebt: %s / %s"
				% [
					TimeFormat.minutes_and_seconds(current),
					TimeFormat.minutes_and_seconds(target),
				]
			)
	return "%d / %d" % [current, target]


func get_status_text(definition: QuestDefinition) -> String:
	if definition == null:
		return ""
	if is_completed(definition):
		return "Abgeschlossen"
	if definition.category == CATEGORY_CHALLENGE:
		return "Herausforderung"
	return "Aktiv" if is_active(definition) else "Wartet auf vorherigen Schritt"


func get_tracker_text() -> String:
	if not _tracking:
		return ""

	var active := get_active_main_quest()
	if active == null:
		return "Hauptquest abgeschlossen"

	var current := get_progress(active.id)
	match active.objective:
		OBJECTIVE_ENTER_FOREST:
			return "Hauptquest: Betritt den Verfluchten Wald"
		OBJECTIVE_KILL_ENEMY:
			return "Hauptquest: Skelette %d/%d" % [current, active.target]
		OBJECTIVE_COLLECT_CRYSTAL:
			return "Hauptquest: Verfluchte Kristalle %d/%d" % [current, active.target]
		OBJECTIVE_DEFEAT_BOSS:
			return "Hauptquest: " + active.tracker_text
	return "Hauptquest: " + get_progress_text(active)


func _load_definitions() -> void:
	_definitions.assign(ResourceDirectory.load_of_type(QUEST_DIR, QuestDefinition))
	_definitions.sort_custom(
		func(a: QuestDefinition, b: QuestDefinition) -> bool:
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

	SaveManager.stage_quest_progress(id, next_value)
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
