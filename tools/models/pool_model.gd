extends RefCounted

const RADIUS := 2.0
const RIM_BLOBS := 9

var _surface: Color
var _highlight: Color
var _rim: Color


func _init(surface: Color, highlight: Color, rim: Color) -> void:
	_surface = surface
	_highlight = highlight
	_rim = rim


func build(builder: RefCounted) -> void:
	for blob in RIM_BLOBS:
		var angle := TAU * blob / RIM_BLOBS
		var place := Vector3(cos(angle), 0.0, sin(angle)) * RADIUS * 0.86
		var size := 0.55 + 0.12 * (blob % 3)
		builder.add_blob(place, Vector3(size, 0.05, size), _rim, 8)
	builder.add_blob(Vector3(0.0, 0.03, 0.0), Vector3(RADIUS * 0.94, 0.05, RADIUS * 0.94), _surface, 13)
	for bubble in 6:
		var turn := bubble * 2.4
		var place := Vector3(cos(turn), 0.0, sin(turn)) * (0.35 + 0.21 * bubble) + Vector3.UP * 0.07
		var size := 0.24 - 0.02 * bubble
		builder.add_blob(place, Vector3(size, 0.07, size), _highlight, 7)
