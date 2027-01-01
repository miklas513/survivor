extends Resource
class_name TroopDefinition

@export var id: StringName = &""
@export var display_name: String = ""
@export var description: String = ""
@export var icon: Texture2D
@export var sort_order: int = 0
@export var scene: PackedScene
@export var first_post: int = 0

@export_group("Fight")
@export var health: float = 100.0
@export var health_per_level: float = 20.0
@export var damage: float = 10.0
@export var damage_per_level: float = 2.0
@export var seconds_per_strike: float = 1.0
@export var reach: float = 1.5
@export var guard_distance: float = 7.0
@export var move_speed: float = 4.5
@export var shot: ShotDefinition


func get_health(level: int) -> float:
	return health + health_per_level * (level - 1)


func get_damage(level: int) -> float:
	return damage + damage_per_level * (level - 1)


func create_soldier(level: int, post: Vector3) -> Soldier:
	var soldier := scene.instantiate() as Soldier
	soldier.enlist(self, level, post)
	return soldier
