extends RefCounted
class_name SavedTurrets

const SAVE_KEY := "turrets"
const KIND := "kind"
const LEVEL := "level"


static func get_kind(site: StringName) -> StringName:
	return StringName(_get_entry(site).get(KIND, ""))


static func get_level(site: StringName) -> int:
	return int(_get_entry(site).get(LEVEL, 0))


static func stage(site: StringName, kind: StringName, level: int) -> void:
	var turrets: Dictionary = SaveManager.data.get(SAVE_KEY, {}).duplicate()
	var entry := _get_entry(site).duplicate()
	entry.merge({KIND: String(kind), LEVEL: level}, true)
	turrets[String(site)] = entry
	SaveManager.data[SAVE_KEY] = turrets


static func sanitize(raw: Dictionary) -> Dictionary:
	var turrets := {}
	for site: Variant in raw:
		if _is_usable(raw[site]):
			turrets[str(site)] = raw[site]
	return turrets


static func _get_entry(site: StringName) -> Dictionary:
	return SaveManager.data.get(SAVE_KEY, {}).get(String(site), {})


static func _is_usable(entry: Variant) -> bool:
	if entry is not Dictionary:
		return false
	var kind: Variant = entry.get(KIND)
	var level: Variant = entry.get(LEVEL)
	return kind is String and not kind.is_empty() and level is int and level > 0
