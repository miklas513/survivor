extends RefCounted
class_name MaterialCatalog

const MATERIAL_DIR := "res://data/materials"

var definitions: Array[CraftingMaterialDefinition] = []


func _init() -> void:
	definitions.assign(ResourceDirectory.load_of_type(MATERIAL_DIR, CraftingMaterialDefinition))
	definitions.sort_custom(
		func(a: CraftingMaterialDefinition, b: CraftingMaterialDefinition) -> bool:
			return a.sort_order < b.sort_order
	)


func get_definition(id: StringName) -> CraftingMaterialDefinition:
	for definition in definitions:
		if definition.id == id:
			return definition
	return null


func describe(amounts: Dictionary[StringName, int]) -> String:
	var parts := PackedStringArray()
	for definition in definitions:
		var amount: int = amounts.get(definition.id, 0)
		if amount > 0:
			parts.append("%d %s" % [amount, definition.display_name])
	return " · ".join(parts)
