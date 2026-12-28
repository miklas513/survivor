extends Resource
class_name MissionDefinition

const OBJECTIVE_PORTALS := &"destroy_portals"
const OBJECTIVE_KILLS := &"kill_enemies"
const OBJECTIVE_UNHURT := &"stay_unhurt"
const OBJECTIVE_CIRCLE := &"hold_circle"

@export var goal: GoalDefinition
@export var id: StringName = &""
@export var title: String = ""
@export var objective: StringName = &""
@export var target: int = 1
@export var time_limit: float = 60.0
@export var reward_gold: int = 0
@export var reward_upgrade: bool = false
@export var item_chance: float = 0.0


func get_reward_text() -> String:
	return "Gratis-Upgrade" if reward_upgrade else "+%d Gold" % reward_gold
