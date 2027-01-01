extends Resource
class_name CityBuildingDefinition

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export var sort_order: int = 0
@export var start_level: int = 0
@export var max_level: int = 10
@export var needed_castle_level: int = 0
@export var price: UpgradePriceDefinition
@export var produced: CraftingMaterialDefinition
@export var hourly_amount_per_level: int = 0
@export var storage_hours_per_level: float = 0.0
@export var smithy_discount_per_level: float = 0.0
@export var speed_per_level: float = 0.0
@export var tap_area: Rect2
@export var sign_area: Rect2
@export var looks: Array[CityLookDefinition] = []


func get_look(level: int) -> CityLookDefinition:
	var current: CityLookDefinition = null
	for look in looks:
		if look.first_level <= level:
			current = look
	return current


func get_next_look_level(level: int) -> int:
	for look in looks:
		if look.first_level > level:
			return look.first_level
	return 0
