extends Resource
class_name PermanentUpgradeDefinition

@export var id: StringName
@export var display_name: String
@export var description: String
@export var icon: Texture2D
@export var building: StringName
@export var building_name: String
@export var stat: StringName
@export var value_per_level: float = 0.02
@export var max_level: int = 10
@export var base_cost: int = 50
@export var cost_step: int = 25
@export var sort_order: int = 0
@export var applies_to_run: bool = false
@export var single_use: bool = false

