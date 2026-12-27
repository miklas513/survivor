extends Resource
class_name UpgradeDefinition
## Data-driven upgrade card definition.

@export var id: StringName
@export var display_name: String
@export var category: String ## "Weapon" | "Passive"
@export var description: String
@export var max_level: int = 5
@export var start_level: int = 0 ## level already owned at run start
