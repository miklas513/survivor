extends RefCounted
class_name EquipmentItem

const MAX_LEVEL := 10
const GROWTH_PER_LEVEL := 0.1

var id: int = 0
var slot: StringName = &""
var rarity: StringName = &""
var set_id: StringName = &""
var unique_id: StringName = &""
var stats: Dictionary[StringName, float] = {}
var runes: Array[StringName] = []
var level: int = 0
var is_new: bool = false


static func from_dictionary(raw: Dictionary) -> EquipmentItem:
	var item := EquipmentItem.new()
	item.id = raw["id"] if raw.get("id") is int else 0
	item.slot = StringName(str(raw.get("slot", "")))
	item.rarity = StringName(str(raw.get("rarity", "")))
	item.set_id = StringName(str(raw.get("set", "")))
	item.unique_id = StringName(str(raw.get("unique", "")))
	item.level = clampi(raw["level"], 0, MAX_LEVEL) if raw.get("level") is int else 0
	item.is_new = raw.get("new") is bool and raw["new"]
	item.runes = _read_runes(raw.get("runes"))
	var raw_stats: Variant = raw.get("stats")
	if raw_stats is Dictionary:
		for stat in raw_stats:
			item.stats[StringName(str(stat))] = _read_number(raw_stats[stat])
	return item


func to_dictionary() -> Dictionary:
	var raw_stats := {}
	for stat in stats:
		raw_stats[String(stat)] = stats[stat]
	var raw := {
		"id": id,
		"slot": String(slot),
		"rarity": String(rarity),
		"set": String(set_id),
		"stats": raw_stats,
		"level": level,
		"new": is_new,
	}
	if not runes.is_empty():
		raw["runes"] = runes.map(func(rune: StringName) -> String: return String(rune))
	if is_unique():
		raw["unique"] = String(unique_id)
	return raw


func is_unique() -> bool:
	return not unique_id.is_empty()


func is_fully_upgraded() -> bool:
	return level >= MAX_LEVEL


func raise_level() -> void:
	if is_fully_upgraded():
		push_error("EquipmentItem: %s %d is already fully upgraded" % [slot, id])
		return
	_multiply_stats(_get_strength(level + 1) / _get_strength(level))
	level += 1


func set_base_stats(base_stats: Dictionary[StringName, float]) -> void:
	stats = base_stats.duplicate()
	_multiply_stats(_get_strength(level))


func _multiply_stats(factor: float) -> void:
	for stat in stats:
		stats[stat] *= factor


static func _get_strength(at_level: int) -> float:
	return 1.0 + GROWTH_PER_LEVEL * at_level


static func _read_runes(raw: Variant) -> Array[StringName]:
	var ids: Array[StringName] = []
	for id: Variant in raw if raw is Array else []:
		if (id is String or id is StringName) and not id.is_empty():
			ids.append(StringName(id))
	return ids


static func _read_number(raw: Variant) -> float:
	return float(raw) if raw is float or raw is int or raw is String else NAN
