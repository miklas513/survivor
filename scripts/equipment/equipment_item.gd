extends RefCounted
class_name EquipmentItem

var id: int = 0
var slot: StringName = &""
var rarity: StringName = &""
var set_id: StringName = &""
var stats: Dictionary[StringName, float] = {}
var is_new: bool = false


static func from_dictionary(raw: Dictionary) -> EquipmentItem:
	var item := EquipmentItem.new()
	item.id = raw["id"] if raw.get("id") is int else 0
	item.slot = StringName(str(raw.get("slot", "")))
	item.rarity = StringName(str(raw.get("rarity", "")))
	item.set_id = StringName(str(raw.get("set", "")))
	item.is_new = raw.get("new") is bool and raw["new"]
	var raw_stats: Variant = raw.get("stats")
	if raw_stats is Dictionary:
		for stat in raw_stats:
			item.stats[StringName(str(stat))] = _read_number(raw_stats[stat])
	return item


func to_dictionary() -> Dictionary:
	var raw_stats := {}
	for stat in stats:
		raw_stats[String(stat)] = stats[stat]
	return {
		"id": id,
		"slot": String(slot),
		"rarity": String(rarity),
		"set": String(set_id),
		"stats": raw_stats,
		"new": is_new,
	}


static func _read_number(raw: Variant) -> float:
	return float(raw) if raw is float or raw is int or raw is String else NAN
