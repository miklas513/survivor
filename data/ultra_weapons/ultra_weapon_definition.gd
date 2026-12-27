extends Resource
class_name UltraWeaponDefinition

@export var id: StringName
@export var display_name: String
@export var description: String
@export var icon: Texture2D
@export var weapon: StringName
@export var passive: StringName
@export var damage_factor: float = 2.5
@export var projectile_scene: PackedScene
@export var weapon_changes: Dictionary = {}


func get_partner(upgrade_id: StringName) -> StringName:
	return passive if upgrade_id == weapon else weapon
