extends Resource
class_name TurretDefinition

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var sort_order: int = 0
@export var max_level: int = 5
@export var price: UpgradePriceDefinition

@export_group("Attack")
@export var damage: float = 10.0
@export var damage_per_level: float = 10.0
@export var seconds_per_shot: float = 1.0
@export var reach: float = 12.0
@export var reach_per_level: float = 0.0
@export var blast_radius: float = 0.0
@export var chill_stacks: int = 0

@export_group("Look")
@export var model: PackedScene
@export var turns_to_target: bool = false
@export var muzzle_height: float = 2.0
@export var shot_model: Mesh
@export var shot_scale: float = 1.0
@export var shot_speed: float = 20.0
@export var shot_arc: float = 0.0
@export var blast_color: Color = Color.WHITE


func get_damage(level: int) -> float:
	return damage + damage_per_level * (level - 1)


func get_reach(level: int) -> float:
	return reach + reach_per_level * (level - 1)
