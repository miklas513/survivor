extends Resource
class_name CityBuildingDefinition

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var sort_order: int = 0
@export var max_level: int = 10
@export var price: UpgradePriceDefinition
@export var produced: CraftingMaterialDefinition
@export var hourly_amount_per_level: int = 0
@export var storage_hours_per_level: float = 0.0
@export var smithy_discount_per_level: float = 0.0
