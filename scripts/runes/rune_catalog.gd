extends RefCounted
class_name RuneCatalog

const RUNE_DIR := "res://data/runes"

static var _shared_definitions: Array[RuneDefinition] = []

var definitions: Array[RuneDefinition] = []


func _init() -> void:
	definitions = _get_shared_definitions()


func get_definition(id: StringName) -> RuneDefinition:
	for definition in definitions:
		if definition.id == id:
			return definition
	return null


func get_tiers() -> Array[int]:
	var tiers: Array[int] = []
	for definition in definitions:
		if definition.tier not in tiers:
			tiers.append(definition.tier)
	return tiers


func get_of_tier(tier: int) -> Array[RuneDefinition]:
	return definitions.filter(
		func(definition: RuneDefinition) -> bool: return definition.tier == tier
	)


static func _get_shared_definitions() -> Array[RuneDefinition]:
	if _shared_definitions.is_empty():
		_shared_definitions.assign(ResourceDirectory.load_of_type(RUNE_DIR, RuneDefinition))
		_shared_definitions.sort_custom(
			func(a: RuneDefinition, b: RuneDefinition) -> bool: return a.sort_order < b.sort_order
		)
	return _shared_definitions
