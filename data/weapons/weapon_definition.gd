extends Resource
class_name WeaponDefinition
## Data-driven weapon definition shared by auto-attacking weapons.

@export var id: StringName
@export var display_name: String
@export var description: String
@export var max_level: int = 5
@export var base_damage: float = 18.0
@export var base_interval: float = 2.2
@export var attack_range: float = 16.0
@export var projectile_scene: PackedScene
