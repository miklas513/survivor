extends RefCounted
class_name GoalGuide

const DISCOVERY_KEY := "goal_%s"


static func introduce(tree: SceneTree, goal: GoalDefinition) -> void:
	GameLog.write("goal appeared", {"id": goal.id})
	var key := StringName(DISCOVERY_KEY % goal.id)
	if goal.always_announced or not SaveManager.is_discovered(key):
		tree.call_group("announcements", "announce", goal.icon, goal.hint_title, goal.hint_text)
	else:
		AudioManager.play_sfx(&"quest_complete", -6.0)
	SaveManager.discover(key)
