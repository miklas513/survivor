extends Node2D

const COLOR := Color(0.015, 0.018, 0.025, 0.9)
const WING_LINE_WIDTH := 1.8

@export var center := Vector2.ZERO
@export var orbit := Vector2(150.0, 34.0)
@export var count := 6
@export var wing_span := 8.0

var _seconds := 0.0


func _process(delta: float) -> void:
	_seconds += delta
	queue_redraw()


func _draw() -> void:
	for index in count:
		var phase := index * 2.39
		var angle := phase + _seconds * (0.11 + 0.017 * index)
		var reach := orbit * (0.55 + 0.45 * sin(phase * 3.1))
		var body := center + Vector2(cos(angle), sin(angle)) * reach
		var span := wing_span * (0.75 + 0.25 * sin(angle))
		var flap := (
			sin(_seconds * (6.0 + index * 0.4) + phase)
			* smoothstep(-0.4, 0.5, sin(_seconds * 0.7 + phase))
		)
		var lift := Vector2(0.0, -span * 0.45 * flap)
		draw_polyline(
			[
				body + Vector2(-span, 0.0) + lift,
				body + Vector2(-span * 0.45, -span * 0.22) + lift * 0.4,
				body,
				body + Vector2(span * 0.45, -span * 0.22) + lift * 0.4,
				body + Vector2(span, 0.0) + lift
			],
			COLOR,
			WING_LINE_WIDTH
		)
