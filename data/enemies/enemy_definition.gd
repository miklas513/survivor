extends Resource
class_name EnemyDefinition
## Data-driven enemy archetype: stats, behaviour and the scene that renders it.

@export var id: StringName
@export var display_name: String
@export var max_health: float = 30.0
@export var move_speed: float = 3.2
@export var contact_damage: float = 8.0
@export var contact_interval: float = 0.8
@export var xp_value: int = 1
@export var behavior: StringName = &"chaser" ## "chaser" | "flyer"
@export var is_elite: bool = false
@export var damage_reduction: float = 0.0 ## fraction, 0..0.9
@export var unlock_time: float = 0.0
@export var spawn_weight: float = 1.0
@export var scene_path: String = ""
