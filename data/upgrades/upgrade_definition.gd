extends Resource
class_name UpgradeDefinition

const WEAPON := "Weapon"
const PASSIVE := "Passive"
const DEFAULT_MAX_LEVEL := 5

@export var id: StringName
@export var display_name: String
@export var category: String
@export var description: String
@export var icon: Texture2D
@export var max_level: int = DEFAULT_MAX_LEVEL
@export var weapon_node_name: String = ""
@export var stat: StringName = &""
@export var stat_bonus: float = 0.0
@export var applies_to_run: bool = false
