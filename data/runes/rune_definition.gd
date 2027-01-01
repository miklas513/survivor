extends Resource
class_name RuneDefinition

@export var id: StringName = &""
@export var display_name: String = ""
@export var icon: Texture2D
@export var stat: StringName = &""
@export var value: float = 0.0
@export var tier: int = 1
@export var gold: int = 0
@export var materials: Dictionary[StringName, int] = {}
@export var sort_order: int = 0


func get_price() -> MaterialPrice:
	return MaterialPrice.new(gold, materials)
