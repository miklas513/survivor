extends Resource
class_name EquipmentStatDefinition

const PERCENT := 100.0

@export var stat: StringName = &""
@export var label: String = ""
@export var value_min: float = 0.0
@export var value_max: float = 0.0
@export var step: float = 0.01
@export var is_percent: bool = true
@export var applies_to_run: bool = false


func describe(value: float) -> String:
	if is_percent:
		return "+%d %% %s" % [roundi(value * PERCENT), label]
	return "+%s %s" % [String.num(value, 1).trim_suffix(".0").replace(".", ","), label]


func describe_change(value: float) -> String:
	return describe(value) if value >= 0.0 else describe(-value).replace("+", "−")
