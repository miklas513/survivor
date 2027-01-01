extends Resource
class_name EquipmentStatDefinition

const PERCENT := 100.0
const SMALLEST_SHOWN := 0.1

@export var stat: StringName = &""
@export var label: String = ""
@export var value_min: float = 0.0
@export var value_max: float = 0.0
@export var step: float = 0.01
@export var is_percent: bool = true
@export var applies_to_run: bool = false


func describe(value: float) -> String:
	var number := String.num(_get_shown(value), 1).trim_suffix(".0").replace(".", ",")
	return "+%s %% %s" % [number, label] if is_percent else "+%s %s" % [number, label]


func describe_change(value: float) -> String:
	return describe(value) if value >= 0.0 else describe(-value).replace("+", "−")


func is_noticeable(change: float) -> bool:
	return absf(_get_shown(change)) >= SMALLEST_SHOWN * 0.5


func _get_shown(value: float) -> float:
	return value * PERCENT if is_percent else value
