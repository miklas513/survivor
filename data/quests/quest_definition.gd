extends Resource
class_name QuestDefinition
## Data-driven main quest or challenge with a single tracked objective.

@export var id: StringName
@export var title: String
@export var description: String
@export var category: StringName = &"challenge" ## "main" | "challenge"
@export var objective: StringName = &"kill_enemy"
@export var filter: StringName
@export var target: int = 1
@export var reward_gold: int = 0
@export var sort_order: int = 0
