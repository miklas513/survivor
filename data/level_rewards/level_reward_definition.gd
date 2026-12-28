extends Resource
class_name LevelRewardDefinition

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var accent_color: Color = Color.WHITE
@export var gold: int = 0
@export var max_health: float = 0.0
@export_range(0.0, 1.0) var heal_share: float = 0.0


func grant(player: Node) -> void:
	if gold > 0:
		RunManager.add_bonus_gold(gold)
	if max_health > 0.0:
		player.call("apply_stat_bonus", &"max_health", max_health)
	if heal_share > 0.0:
		player.call("heal", float(player.get("max_health")) * heal_share)
	GameLog.write("level reward", {"id": id})
