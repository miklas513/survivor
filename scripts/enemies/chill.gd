extends RefCounted
class_name Chill

const STACKS_TO_FREEZE := 5
const STACK_DURATION := 3.0
const FREEZE_DURATION := 1.5
const FROZEN_DAMAGE_FACTOR := 1.3
const UNFROZEN_LOOK_STRENGTH := 0.6

var _slow_per_stack: float
var _can_freeze: bool
var _stacks: int = 0
var _stacks_left: float = 0.0
var _frozen_left: float = 0.0


func _init(slow_per_stack: float, can_freeze: bool) -> void:
	_slow_per_stack = slow_per_stack
	_can_freeze = can_freeze


func apply(stacks: int) -> void:
	if stacks <= 0 or is_frozen():
		return
	_stacks = mini(_stacks + stacks, STACKS_TO_FREEZE)
	_stacks_left = STACK_DURATION
	if _can_freeze and _stacks == STACKS_TO_FREEZE:
		_stacks = 0
		_frozen_left = FREEZE_DURATION


func tick(delta: float) -> void:
	_frozen_left = maxf(0.0, _frozen_left - delta)
	_stacks_left = maxf(0.0, _stacks_left - delta)
	if _stacks_left <= 0.0:
		_stacks = 0


func is_frozen() -> bool:
	return _frozen_left > 0.0


func get_speed_factor() -> float:
	return 0.0 if is_frozen() else 1.0 - _slow_per_stack * _stacks


func get_damage_factor() -> float:
	return FROZEN_DAMAGE_FACTOR if is_frozen() else 1.0


func get_strength() -> float:
	return 1.0 if is_frozen() else float(_stacks) / STACKS_TO_FREEZE * UNFROZEN_LOOK_STRENGTH
