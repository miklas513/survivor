extends Resource
class_name CraftingRecipeDefinition

@export var rarity: StringName = &""
@export var gold: int = 0
@export var materials: Dictionary[StringName, int] = {}
@export var sort_order: int = 0


func get_price() -> MaterialPrice:
	return MaterialPrice.new(gold, materials)
