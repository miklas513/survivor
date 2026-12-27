extends RefCounted
class_name MapCatalog

const MAP_DIR := "res://data/maps"

var definitions: Array[MapDefinition] = []


func _init() -> void:
	definitions.assign(ResourceDirectory.load_of_type(MAP_DIR, MapDefinition))
	definitions.sort_custom(
		func(a: MapDefinition, b: MapDefinition) -> bool: return a.sort_order < b.sort_order
	)


func get_definition(id: StringName) -> MapDefinition:
	for definition in definitions:
		if definition.id == id:
			return definition
	return null


func is_unlocked(definition: MapDefinition) -> bool:
	if definition.unlock_quest.is_empty():
		return true
	return QuestManager.is_completed(QuestManager.get_definition(definition.unlock_quest))
