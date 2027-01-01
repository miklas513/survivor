extends RefCounted
class_name SavedCity

const LEVELS := "city_levels"
const COLLECTIONS := "city_collections"


static func get_level(id: StringName) -> int:
	return _get_value(LEVELS, id)


static func stage_level(id: StringName, level: int) -> void:
	_stage_value(LEVELS, id, level)


static func get_collection(id: StringName) -> int:
	return _get_value(COLLECTIONS, id)


static func stage_collection(id: StringName, unix_time: int) -> void:
	_stage_value(COLLECTIONS, id, unix_time)


static func _get_value(key: String, id: StringName) -> int:
	return int(SaveManager.data.get(key, {}).get(String(id), 0))


static func _stage_value(key: String, id: StringName, value: int) -> void:
	var values: Dictionary = SaveManager.data.get(key, {}).duplicate()
	values[String(id)] = value
	SaveManager.data[key] = values
