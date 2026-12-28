extends RefCounted
class_name EquipmentItem

var slot: StringName = &""
var rarity: StringName = &""
var set_id: StringName = &""
var stats: Dictionary[StringName, float] = {}


static func from_dictionary(raw: Dictionary) -> EquipmentItem:
	var item := EquipmentItem.new()
	item.slot = StringName(str(raw.get("slot", "")))
	item.rarity = StringName(str(raw.get("rarity", "")))
	item.set_id = StringName(str(raw.get("set", "")))
	var raw_stats: Variant = raw.get("stats")
	if raw_stats is Dictionary:
		for stat in raw_stats:
			item.stats[StringName(str(stat))] = float(raw_stats[stat])
	return item


func to_dictionary() -> Dictionary:
	var raw_stats := {}
	for stat in stats:
		raw_stats[String(stat)] = stats[stat]
	return {
		"slot": String(slot),
		"rarity": String(rarity),
		"set": String(set_id),
		"stats": raw_stats,
	}
