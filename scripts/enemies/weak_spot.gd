extends RefCounted
class_name WeakSpot

var _bonus: float = 0.0
var _time_left: float = 0.0


func expose(bonus: float, duration: float) -> void:
	_bonus = bonus
	_time_left = duration


func tick(delta: float) -> void:
	_time_left = maxf(0.0, _time_left - delta)


func get_damage_factor() -> float:
	return 1.0 + _bonus if _time_left > 0.0 else 1.0
