extends Resource
class_name DifficultyDefinition

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var rank: int = 0
@export var color: Color = Color.WHITE
@export var health_mult: float = 1.0
@export var damage_mult: float = 1.0
@export var gold_mult: float = 1.0
@export var material_mult: float = 1.0
@export var unique_drop_chance: float = 0.25
