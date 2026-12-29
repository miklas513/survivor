extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const BARK := Color(0.30, 0.27, 0.28)
const ROPE := Color(0.36, 0.30, 0.22)
const BONE := Color(0.62, 0.56, 0.44)
const HOLLOW := Color(0.02, 0.015, 0.02)
const ROOTS := 7
const FINGERS := 5


func build(s: Sculpture) -> void:
	s.cell = 0.028
	s.triangles = 1100
	s.paint(Surface.BARK, BARK, 1.6)
	s.melt(0.09)
	s.path([Vector3(0.0, 0.0, 0.0), Vector3(0.10, 0.6, 0.0), Vector3(-0.06, 1.15, 0.04), Vector3(-0.02, 1.62, 0.0)], [0.31, 0.21, 0.19, 0.25])
	for root in ROOTS:
		var angle := TAU * root / ROOTS + 0.3 * sin(root * 2.1)
		var way := Vector3(cos(angle), 0.0, sin(angle))
		s.path([way * 0.10 + Vector3.UP * 0.34, way * 0.40 + Vector3.UP * 0.12, way * (0.66 + 0.16 * (root % 3)) - Vector3.UP * 0.02], [0.14, 0.085, 0.022])
	s.melt(0.04)
	for finger in FINGERS:
		_add_finger(s, finger)
	s.melt(0.0)
	s.paint(Surface.LEATHER, ROPE)
	s.limb(Vector3(0.76, 2.34, 0.32), Vector3(0.80, 1.44, 0.30), 0.020, 0.020)
	s.paint(Surface.BONE, BONE)
	s.melt(0.01)
	s.egg(Vector3(0.80, 1.36, 0.30), Vector3(0.095, 0.105, 0.110))
	s.egg(Vector3(0.80, 1.26, 0.34), Vector3(0.062, 0.062, 0.070))
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in Sculpture.SIDES:
			s.egg(Vector3(0.80 + 0.040 * side, 1.35, 0.405), Vector3(0.030, 0.032, 0.040))
	)
	s.melt(0.03)
	s.carve(func() -> void:
		s.egg(Vector3(0.02, 0.95, 0.22), Vector3(0.075, 0.17, 0.12))
	)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.35}


func _add_finger(s: Sculpture, finger: int) -> void:
	var angle := TAU * finger / FINGERS + 0.4
	var way := Vector3(cos(angle), 0.0, sin(angle))
	var tall := 2.35 + 0.25 * sin(finger * 2.4)
	s.path(
		[way * 0.08 + Vector3.UP * 1.50, way * 0.50 + Vector3.UP * 1.86, way * 0.84 + Vector3.UP * tall, way * 0.72 + Vector3.UP * (tall + 0.42), way * 0.40 + Vector3.UP * (tall + 0.66)],
		[0.13, 0.095, 0.070, 0.045, 0.010]
	)
	s.path([way * 0.80 + Vector3.UP * (tall - 0.05), way * 1.06 + Vector3.UP * (tall + 0.18), way * 1.10 + Vector3.UP * (tall + 0.42)], [0.050, 0.030, 0.008])
