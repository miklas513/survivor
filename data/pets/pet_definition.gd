extends Resource
class_name PetDefinition

const UNLOCK_BY_BOSS := &"boss"
const UNLOCK_BY_KILLS := &"kills"
const UNLOCK_BY_QUEST := &"quest"
const UNLOCK_KINDS: Array[StringName] = [UNLOCK_BY_BOSS, UNLOCK_BY_KILLS, UNLOCK_BY_QUEST]

@export var id: StringName
@export var display_name: String
@export var title: String
@export_multiline var description: String
@export var icon: Texture2D
@export var scene: PackedScene
@export var sort_order: int = 0

@export_group("Unlock")
@export var unlock_kind: StringName = UNLOCK_BY_BOSS
@export var unlock_value: int = 1
@export var unlock_quest: StringName = &""
@export var unlock_text: String
@export var price: int = 0

@export_group("Levels")
@export var upgrade_costs: PackedInt32Array = PackedInt32Array()
@export var power: PackedFloat32Array = PackedFloat32Array()
@export var interval: PackedFloat32Array = PackedFloat32Array()
@export var reach: PackedFloat32Array = PackedFloat32Array()
@export_multiline var effect_text: String


func get_max_level() -> int:
	return upgrade_costs.size() + 1


func get_upgrade_cost(level: int) -> int:
	return upgrade_costs[level - 1]


func get_power(level: int) -> float:
	return _value_at(power, level)


func get_interval(level: int) -> float:
	return _value_at(interval, level)


func get_reach(level: int) -> float:
	return _value_at(reach, level)


func describe_effect(level: int) -> String:
	return (
		effect_text
		. format(
			{
				"power": _to_german(get_power(level)),
				"power_percent": str(roundi(get_power(level) * 100.0)),
				"interval": _to_german(get_interval(level)),
				"reach": _to_german(get_reach(level)),
			}
		)
	)


func _value_at(values: PackedFloat32Array, level: int) -> float:
	if values.is_empty():
		return 0.0
	return values[clampi(level - 1, 0, values.size() - 1)]


func _to_german(value: float) -> String:
	return str(snappedf(value, 0.01)).trim_suffix(".0").replace(".", ",")
