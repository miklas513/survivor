extends Node

signal save_loaded
signal game_saved
signal audio_settings_changed
signal equipment_item_added(item: EquipmentItem)

const SAVE_VERSION: int = 2
const DEFAULT_SAVE_PATH := "user://save.cfg"
const META_SECTION := "meta"
const DEFAULT_CHARACTER := "mage"
const DEFAULT_MASTER_VOLUME := 1.0
const DEFAULT_SFX_VOLUME := 1.0
const DEFAULT_MUSIC_VOLUME := 0.7

var save_path: String = DEFAULT_SAVE_PATH
var data: Dictionary = {}


func _ready() -> void:
	load_game()


func reset_progress() -> void:
	data = _default_data()
	save_game()


func has_save_file() -> bool:
	return SaveFile.new(save_path).exists()


func load_game() -> bool:
	data = _default_data()
	if not has_save_file():
		return false

	var config := SaveFile.new(save_path).read()
	if config == null:
		push_warning("SaveManager: %s and its backup are damaged" % save_path)
		return false

	var raw := _fields_of(config)
	data = _sanitize(raw)
	data.merge(_unknown_fields(raw))
	save_loaded.emit()
	return true


func save_game() -> bool:
	var config := ConfigFile.new()
	for key in data.keys():
		config.set_value(META_SECTION, key, data[key])
	var err := SaveFile.new(save_path).write(config)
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


func stage_spending(amount: int) -> bool:
	if amount < 0 or get_gold() < amount:
		return false
	data["gold"] = get_gold() - amount
	return true


func get_material(id: StringName) -> int:
	var materials: Dictionary = data.get("materials", {})
	return int(materials.get(String(id), 0))


func stage_material(id: StringName, amount: int) -> void:
	var materials: Dictionary = data.get("materials", {}).duplicate()
	materials[String(id)] = get_material(id) + amount
	data["materials"] = materials


func can_pay(gold: int, materials: Dictionary[StringName, int]) -> bool:
	return (
		get_gold() >= gold
		and materials.keys().all(
			func(id: StringName) -> bool: return get_material(id) >= materials[id]
		)
	)


func pay(gold: int, materials: Dictionary[StringName, int]) -> bool:
	if not can_pay(gold, materials):
		return false
	data["gold"] = get_gold() - gold
	for id in materials:
		stage_material(id, -materials[id])
	save_game()
	return true


func get_city_level(id: StringName) -> int:
	return int(data.get("city_levels", {}).get(String(id), 0))


func stage_city_level(id: StringName, level: int) -> void:
	_stage_city_value("city_levels", id, level)


func get_city_collection(id: StringName) -> int:
	return int(data.get("city_collections", {}).get(String(id), 0))


func stage_city_collection(id: StringName, unix_time: int) -> void:
	_stage_city_value("city_collections", id, unix_time)


func _stage_city_value(key: String, id: StringName, value: int) -> void:
	var values: Dictionary = data.get(key, {}).duplicate()
	values[String(id)] = value
	data[key] = values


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
	return _merge_unique([DEFAULT_CHARACTER], data.get("unlocked_characters"))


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
	return StringName(str(data.get("selected_character", DEFAULT_CHARACTER)))


func set_selected_character(id: StringName) -> void:
	var key := String(id)
	if key.is_empty():
		return
	data["selected_character"] = key
	save_game()


func is_discovered(id: StringName) -> bool:
	return String(id) in _merge_unique([], data.get("discovered"))


func discover(id: StringName) -> void:
	if String(id).is_empty() or is_discovered(id):
		return
	data["discovered"] = _merge_unique([String(id)], data.get("discovered"))
	save_game()


func get_total_kills() -> int:
	return int(data.get("total_kills", 0))


func get_highest_level() -> int:
	return maxi(1, int(data.get("highest_level", 1)))


func get_boss_victories() -> int:
	return int(data.get("boss_victories", 0))


func get_unlocked_achievements() -> Array[String]:
	return _merge_unique([], data.get("unlocked_achievements"))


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
	return _volume_from(data, "master_volume", DEFAULT_MASTER_VOLUME)


func get_sfx_volume() -> float:
	return _volume_from(data, "sfx_volume", DEFAULT_SFX_VOLUME)


func get_music_volume() -> float:
	return _volume_from(data, "music_volume", DEFAULT_MUSIC_VOLUME)


func is_audio_muted() -> bool:
	return bool(data.get("audio_muted", false))


func set_audio_settings(master: float, sfx: float, muted: bool, music: float) -> void:
	data["master_volume"] = clampf(master, 0.0, 1.0)
	data["sfx_volume"] = clampf(sfx, 0.0, 1.0)
	data["music_volume"] = clampf(music, 0.0, 1.0)
	data["audio_muted"] = muted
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


func set_quest_progress(id: StringName, value: int) -> void:
	stage_quest_progress(id, value)
	save_game()


func stage_quest_progress(id: StringName, value: int) -> void:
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


func get_best_run() -> Dictionary:
	var best: Dictionary = data.get("best_run", {})
	return best.duplicate(true)


func get_beaten_difficulties(map_id: StringName) -> int:
	var beaten: Dictionary = data.get("beaten_difficulties", {})
	return int(beaten.get(String(map_id), 0))


func get_endless_record(map_id: StringName) -> int:
	var records: Dictionary = data.get("endless_records", {})
	return int(records.get(String(map_id), 0))


func _raise_map_value(key: String, map_id: String, value: int) -> void:
	var values: Dictionary = data.get(key, {}).duplicate()
	values[map_id] = maxi(value, int(values.get(map_id, 0)))
	data[key] = values


func record_run(stats: Dictionary) -> void:
	var run := _run_from_stats(stats)
	if not _is_better_run(run, get_best_run()):
		return
	data["best_run"] = run
	save_game()


func complete_run(stats: Dictionary) -> int:
	var run := _run_from_stats(stats)
	var data_before_run := data.duplicate(true)

	var is_expedition := bool(stats.get("expedition", false))
	if not is_expedition and _is_better_run(run, get_best_run()):
		data["best_run"] = run
	data["gold"] = get_gold() + int(run["gold"])
	data["total_kills"] = get_total_kills() + int(run["kills"])
	data["highest_level"] = maxi(get_highest_level(), int(run["level"]))
	if run["victory"] and not is_expedition:
		data["boss_victories"] = get_boss_victories() + 1
	var map_id := String(stats.get("map", &""))
	if run["victory"] and not map_id.is_empty():
		_raise_map_value("beaten_difficulties", map_id, int(stats["difficulty_rank"]) + 1)
	if bool(stats.get("endless", false)):
		_raise_map_value("endless_records", map_id, int(run["time"]))
	data["unlocked_achievements"] = _merge_unique(
		get_unlocked_achievements(), stats.get("achievements")
	)

	if data != data_before_run:
		save_game()
	return get_gold()


func _run_from_stats(stats: Dictionary) -> Dictionary:
	return {
		"time": maxf(0.0, _number_from(stats, "time", 0.0)),
		"kills": maxi(0, _int_from(stats, "kills", 0)),
		"level": maxi(1, _int_from(stats, "level", 1)),
		"gold": maxi(0, _int_from(stats, "gold", 0)),
		"victory": _bool_from(stats, "victory"),
	}


func _default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"gold": 0,
		"materials": {},
		"city_levels": {},
		"city_collections": {},
		"permanent_upgrades": {},
		"unlocked_characters": [DEFAULT_CHARACTER],
		"selected_character": DEFAULT_CHARACTER,
		"total_kills": 0,
		"highest_level": 1,
		"boss_victories": 0,
		"unlocked_achievements": [],
		"discovered": [],
		"pets": {},
		"selected_pet": "",
		"master_volume": DEFAULT_MASTER_VOLUME,
		"sfx_volume": DEFAULT_SFX_VOLUME,
		"music_volume": DEFAULT_MUSIC_VOLUME,
		"audio_muted": false,
		"touch_controls_on_desktop": false,
		"best_run": _run_from_stats({}),
		"beaten_difficulties": {},
		"endless_records": {},
		"equipment": {},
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


func _fields_of(config: ConfigFile) -> Dictionary:
	var fields: Dictionary = {}
	if config.has_section(META_SECTION):
		for key in config.get_section_keys(META_SECTION):
			fields[key] = config.get_value(META_SECTION, key)
	return fields


func _unknown_fields(raw: Dictionary) -> Dictionary:
	var unknown := raw.duplicate(true)
	for key: String in _default_data():
		unknown.erase(key)
	return unknown


func _sanitize(raw: Dictionary) -> Dictionary:
	var best_run := _run_from_stats(_dictionary_from(raw, "best_run"))
	var best_run_victories := 1 if best_run["victory"] else 0
	var characters := _merge_unique([DEFAULT_CHARACTER], raw.get("unlocked_characters"))
	var selected_character := str(raw.get("selected_character", DEFAULT_CHARACTER))
	if selected_character not in characters:
		selected_character = DEFAULT_CHARACTER

	return {
		"version": maxi(SAVE_VERSION, _int_from(raw, "version", 0)),
		"gold": maxi(0, _int_from(raw, "gold", 0)),
		"materials": _positive_counts(_dictionary_from(raw, "materials")),
		"city_levels": _positive_counts(_dictionary_from(raw, "city_levels")),
		"city_collections": _positive_counts(_dictionary_from(raw, "city_collections")),
		"permanent_upgrades": _positive_counts(_dictionary_from(raw, "permanent_upgrades")),
		"unlocked_characters": characters,
		"selected_character": selected_character,
		"total_kills": maxi(0, _int_from(raw, "total_kills", best_run["kills"])),
		"highest_level": maxi(1, _int_from(raw, "highest_level", best_run["level"])),
		"boss_victories": maxi(0, _int_from(raw, "boss_victories", best_run_victories)),
		"unlocked_achievements": _merge_unique([], raw.get("unlocked_achievements")),
		"discovered": _merge_unique([], raw.get("discovered")),
		"pets": _positive_counts(_dictionary_from(raw, "pets")),
		"selected_pet": str(raw.get("selected_pet", "")),
		"master_volume": _volume_from(raw, "master_volume", DEFAULT_MASTER_VOLUME),
		"sfx_volume": _volume_from(raw, "sfx_volume", DEFAULT_SFX_VOLUME),
		"music_volume": _volume_from(raw, "music_volume", DEFAULT_MUSIC_VOLUME),
		"audio_muted": _bool_from(raw, "audio_muted"),
		"touch_controls_on_desktop": _bool_from(raw, "touch_controls_on_desktop"),
		"best_run": best_run,
		"beaten_difficulties": _positive_counts(_dictionary_from(raw, "beaten_difficulties")),
		"endless_records": _positive_counts(_dictionary_from(raw, "endless_records")),
		"equipment":
		EquipmentMigration.upgrade(_dictionary_from(raw, "equipment"), selected_character),
		"quests": _positive_counts(_dictionary_from(raw, "quests")),
	}


func _int_from(source: Dictionary, key: Variant, default_value: int) -> int:
	return int(_number_from(source, key, default_value))


func _number_from(source: Dictionary, key: Variant, default_value: float) -> float:
	var value: Variant = source.get(key)
	return value if value is int or value is float else default_value


func _bool_from(source: Dictionary, key: String) -> bool:
	var value: Variant = source.get(key)
	return value if value is bool else false


func _dictionary_from(source: Dictionary, key: String) -> Dictionary:
	var value: Variant = source.get(key)
	return value if value is Dictionary else {}


func _positive_counts(raw_counts: Dictionary) -> Dictionary:
	var counts: Dictionary = {}
	for key in raw_counts:
		var count := _int_from(raw_counts, key, 0)
		if count > 0:
			counts[str(key)] = count
	return counts


func _merge_unique(existing: Array[String], additions: Variant) -> Array[String]:
	var merged := existing.duplicate()
	if additions is not Array:
		return merged
	for addition in additions:
		var text := str(addition).strip_edges()
		if not text.is_empty() and text not in merged:
			merged.append(text)
	return merged


func _volume_from(source: Dictionary, key: String, default_volume: float) -> float:
	return clampf(_number_from(source, key, default_volume), 0.0, 1.0)
