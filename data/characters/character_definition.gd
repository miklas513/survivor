extends Resource
class_name CharacterDefinition
## Data-driven playable character: stats, start weapon and unlock condition.

@export var id: StringName
@export var display_name: String
@export var title: String
@export var description: String
@export var start_weapon: StringName
@export var start_weapon_name: String
@export var health_mult: float = 1.0
@export var move_speed_mult: float = 1.0
@export var damage_mult: float = 1.0
@export var attack_speed_mult: float = 1.0
@export var armor: float = 0.0
@export var healing_mult: float = 1.0
@export var critical_chance: float = 0.0
@export var playable: bool = false
@export var unlock_kind: StringName = &"default"
@export var unlock_value: int = 0
@export var unlock_text: String
@export var sort_order: int = 0
