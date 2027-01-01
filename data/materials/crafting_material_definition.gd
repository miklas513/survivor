extends Resource
class_name CraftingMaterialDefinition

@export var id: StringName = &""
@export var display_name: String = ""
@export var icon: Texture2D
@export var color: Color = Color.WHITE
@export var pickup_mesh: Mesh
@export var pickup_scale: float = 1.0
@export var sort_order: int = 0
@export var trade_value: int = 1
