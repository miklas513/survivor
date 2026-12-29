extends Resource
class_name LevelRewardDefinition

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var icon: Texture2D
@export var accent_color: Color = Color.WHITE
@export var gold: int = 0
@export var heal: float = 0.0


func grant(player: Node) -> void:
	if gold > 0:
		RunManager.add_bonus_gold(gold)
	if heal > 0.0:
		player.call("heal", heal)
	GameLog.write("level reward", {"id": id})
