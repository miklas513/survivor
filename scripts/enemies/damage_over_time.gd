extends RefCounted
class_name DamageOverTime

const TICK_INTERVAL := 0.5

var _dps: float = 0.0
var _time_left: float = 0.0
var _until_tick: float = 0.0


func apply(dps: float, duration: float) -> void:
	if dps <= 0.0 or duration <= 0.0:
		return
	_dps = maxf(_dps, dps)
	_time_left = maxf(_time_left, duration)


func tick(delta: float) -> float:
	if _time_left <= 0.0:
		_dps = 0.0
		_until_tick = 0.0
		return 0.0

	_time_left -= delta
	_until_tick -= delta
	if _until_tick > 0.0:
		return 0.0
	_until_tick = TICK_INTERVAL
	return _dps * TICK_INTERVAL
