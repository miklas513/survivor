extends Node

signal save_loaded
signal game_saved
signal audio_settings_changed

const SAVE_VERSION: int = 1
const DEFAULT_SAVE_PATH := "user://save.cfg"
const META_SECTION := "meta"

var save_path: String = DEFAULT_SAVE_PATH
var data: Dictionary = {}


func _ready() -> void:
	load_game()


func reset_progress() -> void:
	data = _default_data()
	save_game()


func has_save_file() -> bool:
	return FileAccess.file_exists(save_path)


func load_game() -> bool:
	data = _default_data()
	if not has_save_file():
		return false

	var config := ConfigFile.new()
	var err := config.load(save_path)
	if err != OK:
		push_warning("SaveManager: could not load %s (%s)" % [save_path, error_string(err)])
		return false

	var raw: Dictionary = {
		"version": int(config.get_value(META_SECTION, "version", 0)),
	}
	for key in [
		"gold", "permanent_upgrades", "unlocked_characters", "selected_character",
		"total_kills", "highest_level", "boss_victories", "unlocked_achievements",
		"master_volume", "sfx_volume", "music_volume", "audio_muted", "best_run", "quests",
		"touch_controls_on_desktop",
	]:
		if config.has_section_key(META_SECTION, key):
			raw[key] = config.get_value(META_SECTION, key)

	raw = _migrate(raw, int(raw.get("version", 0)))
	data = _sanitize(raw)
	save_loaded.emit()
	return true


func save_game() -> bool:
	data["version"] = SAVE_VERSION
	var config := ConfigFile.new()
	for key in data.keys():
		config.set_value(META_SECTION, key, data[key])
	var err := config.save(save_path)
	if err != OK:
		push_warning("SaveManager: could not save %s (%s)" % [save_path, error_string(err)])
		return false
	game_saved.emit()
	return true


func get_gold() -> int:
	return int(data.get("gold", 0))


func add_gold(amount: int) -> void:
	if amount <= 0:
		return
	data["gold"] = get_gold() + amount
	save_game()


func spend_gold(amount: int) -> bool:
	if amount < 0 or get_gold() < amount:
		return false
	data["gold"] = get_gold() - amount
	save_game()
	return true


func get_permanent_upgrade(id: StringName) -> int:
	var upgrades: Dictionary = data.get("permanent_upgrades", {})
	return int(upgrades.get(String(id), 0))


func get_permanent_upgrades() -> Dictionary:
	var upgrades: Dictionary = data.get("permanent_upgrades", {})
	return upgrades.duplicate(true)


func set_permanent_upgrade(id: StringName, level: int) -> void:
	if String(id).is_empty():
		return
	var upgrades := get_permanent_upgrades()
	var key := String(id)
	var next_level := maxi(0, level)
	if next_level <= 0:
		upgrades.erase(key)
	else:
		upgrades[key] = next_level
	data["permanent_upgrades"] = upgrades
	save_game()


func get_unlocked_characters() -> Array[String]:
	var result: Array[String] = []
	for character in data.get("unlocked_characters", []):
		var id := str(character)
		if not id.is_empty() and id not in result:
			result.append(id)
	if "mage" not in result:
		result.push_front("mage")
	return result


func is_character_unlocked(id: StringName) -> bool:
	return String(id) in get_unlocked_characters()


func unlock_character(id: StringName) -> void:
	var key := String(id)
	if key.is_empty():
		return
	var characters := get_unlocked_characters()
	if key in characters:
		return
	characters.append(key)
	data["unlocked_characters"] = characters
	save_game()


func get_selected_character() -> StringName:
	return StringName(str(data.get("selected_character", "mage")))


func set_selected_character(id: StringName) -> void:
	var key := String(id)
	if key.is_empty():
		return
	data["selected_character"] = key
	save_game()


func get_total_kills() -> int:
	return int(data.get("total_kills", 0))


func get_highest_level() -> int:
	return maxi(1, int(data.get("highest_level", 1)))


func get_boss_victories() -> int:
	return int(data.get("boss_victories", 0))


func get_unlocked_achievements() -> Array[String]:
	var result: Array[String] = []
	for entry in data.get("unlocked_achievements", []):
		var title := str(entry)
		if not title.is_empty() and title not in result:
			result.append(title)
	return result


func is_achievement_unlocked(title: String) -> bool:
	return title.strip_edges() in get_unlocked_achievements()


func unlock_achievement(title: String) -> bool:
	var key := title.strip_edges()
	if key.is_empty() or is_achievement_unlocked(key):
		return false
	var achievements := get_unlocked_achievements()
	achievements.append(key)
	data["unlocked_achievements"] = achievements
	save_game()
	return true


func get_master_volume() -> float:
	return clampf(float(data.get("master_volume", 1.0)), 0.0, 1.0)


func get_sfx_volume() -> float:
	return clampf(float(data.get("sfx_volume", 1.0)), 0.0, 1.0)


func get_music_volume() -> float:
	return clampf(float(data.get("music_volume", 0.7)), 0.0, 1.0)


func is_audio_muted() -> bool:
	return bool(data.get("audio_muted", false))


func set_audio_settings(master: float, sfx: float, muted: bool, music := -1.0, save := true) -> void:
	data["master_volume"] = clampf(master, 0.0, 1.0)
	data["sfx_volume"] = clampf(sfx, 0.0, 1.0)
	if music >= 0.0:
		data["music_volume"] = clampf(music, 0.0, 1.0)
	data["audio_muted"] = muted
	if save:
		save_game()
	audio_settings_changed.emit()


func is_touch_controls_on_desktop() -> bool:
	return bool(data.get("touch_controls_on_desktop", false))


func set_touch_controls_on_desktop(value: bool) -> void:
	data["touch_controls_on_desktop"] = value
	save_game()


func get_quest_progress(id: StringName) -> int:
	var quests: Dictionary = data.get("quests", {})
	return int(quests.get(String(id), 0))


func get_all_quest_progress() -> Dictionary:
	var quests: Dictionary = data.get("quests", {})
	return quests.duplicate(true)


func set_quest_progress(id: StringName, value: int, save := true) -> void:
	if String(id).is_empty():
		return
	var quests := get_all_quest_progress()
	var key := String(id)
	var next_value := maxi(0, value)
	if next_value <= 0:
		quests.erase(key)
	else:
		quests[key] = next_value
	data["quests"] = quests
	if save:
		save_game()


func get_best_run() -> Dictionary:
	var best: Dictionary = data.get("best_run", {})
	return best.duplicate(true)


func record_run(stats: Dictionary) -> void:
	var run := _run_from_stats(stats)
	if not _is_better_run(run, get_best_run()):
		return
	data["best_run"] = run
	save_game()


func complete_run(stats: Dictionary) -> int:
	var run := _run_from_stats(stats)
	var reward := maxi(0, int(run.get("gold", 0)))
	var changed := false
	if _is_better_run(run, get_best_run()):
		data["best_run"] = run
		changed = true
	if reward > 0:
		data["gold"] = get_gold() + reward
		changed = true

	var total_kills := get_total_kills() + int(run.get("kills", 0))
	if total_kills != get_total_kills():
		data["total_kills"] = total_kills
		changed = true
	var highest_level := maxi(get_highest_level(), int(run.get("level", 1)))
	if highest_level != get_highest_level():
		data["highest_level"] = highest_level
		changed = true
	if bool(run.get("victory", false)):
		data["boss_victories"] = get_boss_victories() + 1
		changed = true

	var achievements := get_unlocked_achievements()
	var achievement_count := achievements.size()
	var raw_achievements = stats.get("achievements", [])
	if raw_achievements is Array:
		for entry in raw_achievements:
			var title := str(entry).strip_edges()
			if not title.is_empty() and title not in achievements:
				achievements.append(title)
	if achievements.size() != achievement_count:
		data["unlocked_achievements"] = achievements
		changed = true

	if changed:
		save_game()
	return get_gold()


func _run_from_stats(stats: Dictionary) -> Dictionary:
	return {
		"time": maxf(0.0, float(stats.get("time", 0.0))),
		"kills": maxi(0, int(stats.get("kills", 0))),
		"level": maxi(1, int(stats.get("level", 1))),
		"gold": maxi(0, int(stats.get("gold", 0))),
		"victory": bool(stats.get("victory", false)),
	}


func _default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"gold": 0,
		"permanent_upgrades": {},
		"unlocked_characters": ["mage"],
		"selected_character": "mage",
		"total_kills": 0,
		"highest_level": 1,
		"boss_victories": 0,
		"unlocked_achievements": [],
		"master_volume": 1.0,
		"sfx_volume": 1.0,
		"music_volume": 0.7,
		"audio_muted": false,
		"touch_controls_on_desktop": false,
		"best_run": {
			"time": 0.0,
			"kills": 0,
			"level": 1,
			"gold": 0,
			"victory": false,
		},
		"quests": {},
	}


func _is_better_run(candidate: Dictionary, current: Dictionary) -> bool:
	var candidate_victory := bool(candidate.get("victory", false))
	var current_victory := bool(current.get("victory", false))
	if candidate_victory != current_victory:
		return candidate_victory

	var candidate_time := float(candidate.get("time", 0.0))
	var current_time := float(current.get("time", 0.0))
	if not is_equal_approx(candidate_time, current_time):
		return candidate_time > current_time

	var candidate_kills := int(candidate.get("kills", 0))
	var current_kills := int(current.get("kills", 0))
	if candidate_kills != current_kills:
		return candidate_kills > current_kills

	return int(candidate.get("level", 1)) > int(current.get("level", 1))


func _migrate(raw: Dictionary, from_version: int) -> Dictionary:
	if from_version < SAVE_VERSION:
		raw["version"] = SAVE_VERSION
	return raw


func _sanitize(raw: Dictionary) -> Dictionary:
	var out := _default_data()
	out["version"] = SAVE_VERSION
	out["gold"] = maxi(0, int(raw.get("gold", 0)))

	var upgrades: Dictionary = {}
	var raw_upgrades = raw.get("permanent_upgrades", {})
	if raw_upgrades is Dictionary:
		for key in raw_upgrades.keys():
			var level := maxi(0, int(raw_upgrades[key]))
			if level > 0:
				upgrades[str(key)] = level
	out["permanent_upgrades"] = upgrades

	var characters: Array[String] = ["mage"]
	var raw_characters = raw.get("unlocked_characters", [])
	if raw_characters is Array:
		for character in raw_characters:
			var id := str(character)
			if not id.is_empty() and id not in characters:
				characters.append(id)
	out["unlocked_characters"] = characters

	var selected := str(raw.get("selected_character", "mage"))
	if not selected in characters:
		selected = "mage"
	out["selected_character"] = selected

	var best: Dictionary = {
		"time": 0.0,
		"kills": 0,
		"level": 1,
		"gold": 0,
		"victory": false,
	}
	var raw_best = raw.get("best_run", {})
	if raw_best is Dictionary:
		best["time"] = maxf(0.0, float(raw_best.get("time", 0.0)))
		best["kills"] = maxi(0, int(raw_best.get("kills", 0)))
		best["level"] = maxi(1, int(raw_best.get("level", 1)))
		best["gold"] = maxi(0, int(raw_best.get("gold", 0)))
		best["victory"] = bool(raw_best.get("victory", false))
	out["best_run"] = best

	out["total_kills"] = maxi(0, int(raw.get("total_kills", best["kills"])))
	out["highest_level"] = maxi(1, int(raw.get("highest_level", best["level"])))
	out["boss_victories"] = maxi(
		0, int(raw.get("boss_victories", 1 if bool(best["victory"]) else 0))
	)

	var achievements: Array[String] = []
	var raw_achievements = raw.get("unlocked_achievements", [])
	if raw_achievements is Array:
		for entry in raw_achievements:
			var title := str(entry).strip_edges()
			if not title.is_empty() and title not in achievements:
				achievements.append(title)
	out["unlocked_achievements"] = achievements

	out["master_volume"] = clampf(float(raw.get("master_volume", 1.0)), 0.0, 1.0)
	out["sfx_volume"] = clampf(float(raw.get("sfx_volume", 1.0)), 0.0, 1.0)
	out["music_volume"] = clampf(float(raw.get("music_volume", 0.7)), 0.0, 1.0)
	out["audio_muted"] = bool(raw.get("audio_muted", false))
	out["touch_controls_on_desktop"] = bool(raw.get("touch_controls_on_desktop", false))

	var quests: Dictionary = {}
	var raw_quests = raw.get("quests", {})
	if raw_quests is Dictionary:
		for key in raw_quests.keys():
			var value := maxi(0, int(raw_quests[key]))
			if value > 0:
				quests[str(key)] = value
	out["quests"] = quests

	return out
