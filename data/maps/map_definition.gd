extends Resource
class_name MapDefinition

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var icon: Texture2D
@export var sort_order: int = 0
@export_file("*.tscn") var scene_path: String
@export_dir var wave_directory: String
@export_dir var enemy_directory: String
@export var miniboss_id: StringName
@export var boss_id: StringName
@export var victory_text: String
@export var victory_achievement: String
@export var victory_gold: int = 200
@export var expedition_seconds: float = 0.0
@export var unlock_quest: StringName = &""
@export var unlock_text: String = ""
@export var is_defence: bool = false
@export var overlay: PackedScene
@export var victory_materials: Dictionary[StringName, int] = {}


func is_expedition() -> bool:
	return expedition_seconds > 0.0


func has_endless() -> bool:
	return not is_expedition() and not is_defence
