extends RefCounted
class_name TimedBoost

var _hero: Node
var _stat: StringName
var _amount: float
var _seconds_left: float


func _init(hero: Node, definition: ShrineDefinition) -> void:
	_hero = hero
	_stat = definition.stat
	_amount = definition.amount
	_seconds_left = definition.duration
	_change_stat(_amount)


func tick(delta: float) -> void:
	_seconds_left -= delta
	if _seconds_left <= 0.0 and is_instance_valid(_hero):
		_change_stat(-_amount)


func is_active() -> bool:
	return _seconds_left > 0.0


func _change_stat(change: float) -> void:
	_hero.set(_stat, float(_hero.get(_stat)) + change)
