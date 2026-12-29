extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const BARK := Color(0.42, 0.37, 0.32)
const HOLLOW := Color(0.04, 0.03, 0.02)
const ROOTS := 6


func build(s: Sculpture) -> void:
	s.cell = 0.03
	s.triangles = 1150
	s.paint(Surface.BARK, BARK, 1.7)
	s.melt(0.1)
	s.path([Vector3(0, 0.0, 0), Vector3(0.04, 0.55, 0.02), Vector3(-0.08, 1.15, 0.0), Vector3(0.04, 1.75, 0.04)], [0.32, 0.23, 0.2, 0.19])
	for root in ROOTS:
		var angle := TAU * root / ROOTS + 0.35 * sin(root * 2.7)
		var way := Vector3(cos(angle), 0.0, sin(angle))
		var bend := Vector3(-way.z, 0.0, way.x) * 0.14 * sin(root * 5.1)
		s.path([Vector3(0.0, 0.32, 0.0) + way * 0.12, way * 0.45 + Vector3.UP * 0.08, way * 0.85 + bend], [0.15, 0.10, 0.035])
	s.melt(0.05)
	s.path([Vector3(0.02, 1.65, 0.03), Vector3(-0.3, 2.15, 0.1), Vector3(-0.28, 2.6, 0.0), Vector3(-0.52, 2.95, -0.08)], [0.17, 0.115, 0.075, 0.022])
	s.path([Vector3(0.04, 1.7, 0.03), Vector3(0.42, 2.05, -0.05), Vector3(0.62, 2.45, 0.06), Vector3(0.95, 2.62, 0.02)], [0.15, 0.10, 0.065, 0.02])
	s.path([Vector3(0.6, 2.4, 0.05), Vector3(0.56, 2.75, 0.18), Vector3(0.68, 3.02, 0.22)], [0.06, 0.04, 0.016])
	s.path([Vector3(-0.29, 2.4, 0.05), Vector3(-0.05, 2.7, 0.22), Vector3(-0.02, 3.0, 0.34)], [0.06, 0.042, 0.016])
	s.path([Vector3(-0.06, 1.1, 0.02), Vector3(-0.48, 1.4, 0.28), Vector3(-0.72, 1.72, 0.34), Vector3(-0.98, 1.75, 0.5)], [0.12, 0.075, 0.05, 0.018])
	s.path([Vector3(0.0, 1.45, 0.0), Vector3(0.2, 1.7, 0.42), Vector3(0.14, 2.0, 0.66)], [0.1, 0.06, 0.018])
	s.path([Vector3(0.0, 1.5, -0.04), Vector3(-0.12, 1.85, -0.44), Vector3(0.02, 2.2, -0.68)], [0.1, 0.06, 0.018])
	s.paint(Surface.VOID, HOLLOW)
	s.melt(0.03)
	s.carve(func() -> void:
		s.egg(Vector3(-0.03, 0.88, 0.22), Vector3(0.085, 0.16, 0.12))
	)
