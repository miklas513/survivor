extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const BARK := Color(0.40, 0.31, 0.24)
const WOOD := Color(0.62, 0.47, 0.30)
const HOLLOW := Color(0.05, 0.035, 0.025)
const MOSS := Color(0.24, 0.30, 0.11)


func build(s: Sculpture) -> void:
	s.cell = 0.035
	s.triangles = 900
	s.texture_size = 512
	s.paint(Surface.BARK, BARK, 1.9)
	s.melt(0.06)
	s.path([Vector3(-2.75, 0.40, 0.03), Vector3(-0.9, 0.44, -0.03), Vector3(1.0, 0.43, 0.03), Vector3(2.7, 0.38, -0.02)], [0.36, 0.40, 0.39, 0.33])
	s.path([Vector3(0.95, 0.7, 0.1), Vector3(1.15, 1.05, 0.2), Vector3(1.4, 1.3, 0.16)], [0.13, 0.085, 0.045])
	s.path([Vector3(-1.05, 0.65, -0.1), Vector3(-1.2, 0.9, -0.3), Vector3(-1.1, 1.12, -0.36)], [0.11, 0.07, 0.035])
	s.path([Vector3(-0.3, 0.55, 0.3), Vector3(-0.45, 0.62, 0.52)], [0.09, 0.055])
	s.melt(0.02)
	s.carve(func() -> void:
		for side: float in Sculpture.SIDES:
			s.block(Vector3(3.05 * side, 0.45, 0.0), Vector3(0.62, 1.2, 1.2), Vector3(0.0, 9.0 * side, 6.0))
		s.paint(Surface.VOID, HOLLOW)
		s.limb(Vector3(2.4, 0.39, 0.0), Vector3(3.0, 0.38, 0.0), 0.16, 0.24)
	)
	s.melt(0.01)
	s.paint(Surface.BARK, WOOD, 0.5)
	s.limb(Vector3(-2.72, 0.40, 0.03), Vector3(-2.69, 0.40, 0.03), 0.29, 0.29)
	s.paint(Surface.MOSS, MOSS, 1.6)
	s.melt(0.08)
	for patch in 6:
		var x := -2.1 + 0.82 * patch
		s.egg(Vector3(x, 0.75 + 0.02 * sin(patch * 2.0), 0.08 * sin(patch * 3.1)), Vector3(0.40 + 0.08 * (patch % 2), 0.08, 0.24))
