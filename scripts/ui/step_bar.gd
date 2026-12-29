extends Control
class_name StepBar

const SOCKET_COLOR := Color(0.03, 0.024, 0.02)
const RIM_COLOR := Color(0.36, 0.29, 0.18)
const EMPTY_COLOR := Color(0.13, 0.115, 0.1)
const SHINE := 0.35
const SHADE := 0.4

var _step_size := Vector2.ZERO
var _gap: float = 0.0
var _reached: int = 0
var _count: int = 0
var _color := Color.WHITE


func _init(reached: int, count: int, color: Color, step_size: Vector2, gap: float) -> void:
	_reached = reached
	_count = count
	_color = color
	_step_size = step_size
	_gap = gap
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	custom_minimum_size = Vector2(count * (step_size.x + gap) - gap, step_size.y)


func _draw() -> void:
	for index in _count:
		var step := Rect2(Vector2(index * (_step_size.x + _gap), 0.0), _step_size)
		draw_rect(step, RIM_COLOR)
		draw_rect(step.grow(-1.0), SOCKET_COLOR)
		_draw_enamel(step.grow(-2.0), _color if index < _reached else EMPTY_COLOR)


func _draw_enamel(area: Rect2, color: Color) -> void:
	draw_rect(area, color)
	var line := Vector2(area.size.x, 1.0)
	draw_rect(Rect2(area.position, line), color.lightened(SHINE))
	draw_rect(Rect2(area.position + Vector2(0.0, area.size.y - 1.0), line), color.darkened(SHADE))
