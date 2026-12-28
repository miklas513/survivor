extends RefCounted

const ARMS := 3
const STEPS := 7
const RADIUS := 1.25

var _glow: Color
var _deep: Color


func _init(glow: Color, deep: Color) -> void:
	_glow = glow
	_deep = deep


func build(builder: RefCounted) -> void:
	builder.add_blob(Vector3(0.0, 0.07, 0.0), Vector3(RADIUS, 0.05, RADIUS), builder.glowing(_deep), 14)
	builder.add_blob(Vector3(0.0, 0.13, 0.0), Vector3(0.32, 0.08, 0.32), builder.glowing(Color.WHITE), 8)
	for arm in ARMS:
		for step in STEPS:
			var share := (step + 1) / float(STEPS)
			var angle := TAU * arm / ARMS + share * 2.6
			var place := Vector3(cos(angle), 0.0, sin(angle)) * share * RADIUS * 0.88
			var size := 0.26 - 0.16 * share
			builder.add_blob(place + Vector3.UP * 0.13, Vector3(size, 0.05, size), builder.glowing(_glow), 6)
