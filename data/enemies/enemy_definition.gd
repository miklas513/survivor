extends Resource
class_name EnemyDefinition

const BEHAVIOR_CHASER := &"chaser"
const BEHAVIOR_FLYER := &"flyer"

@export var id: StringName
@export var display_name: String
@export var max_health: float = 30.0
@export var move_speed: float = 3.2
@export var contact_damage: float = 8.0
@export var contact_interval: float = 0.8
@export var xp_value: int = 1
@export var behavior: StringName = BEHAVIOR_CHASER
@export var is_elite: bool = false
@export var damage_reduction: float = 0.0
@export var health_drop_chance: float = 0.01
@export var dropped_material: CraftingMaterialDefinition
@export var material_drop_chance: float = 0.0
@export var unlock_time: float = 0.0
@export var spawn_weight: float = 1.0
@export var scene_path: String = ""
