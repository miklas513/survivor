extends Resource
class_name UpgradeDefinition

@export var id: StringName
@export var display_name: String
@export var category: String
@export var description: String
@export var icon: Texture2D
@export var max_level: int = 5
@export var start_level: int = 0
@export var weapon_node_name: String = ""
@export var stat: StringName = &""
@export var stat_bonus: float = 0.0
