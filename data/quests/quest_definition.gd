extends Resource
class_name QuestDefinition

@export var id: StringName
@export var title: String
@export var description: String
@export var category: StringName = &"challenge"
@export var objective: StringName = &"kill_enemy"
@export var filter: StringName
@export var target: int = 1
@export var reward_gold: int = 0
@export var sort_order: int = 0
@export var target_name: String
@export var tracker_text: String
@export var unlocked_map_name: String
@export var prerequisite: StringName = &""
