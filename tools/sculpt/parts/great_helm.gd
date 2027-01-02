extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const PLUME := Color(0.74, 0.09, 0.07)
const VISOR := Color(0.02, 0.02, 0.025)


static func add_great_helm(s: Sculpture, steel: Color) -> void:
	s.paint(Surface.METAL, steel)
	s.melt(0.018)
	s.limb(Vector3(0.0, 1.60, 0.012), Vector3(0.0, 1.725, 0.0), 0.122, 0.138, 1.08)
	s.egg(Vector3(0.0, 1.605, 0.085), Vector3(0.096, 0.128, 0.090))
	s.limb(Vector3(0.0, 1.52, 0.165), Vector3(0.0, 1.72, 0.155), 0.012, 0.016)
	s.melt(0.0)
	s.paint(Surface.VOID, VISOR)
	s.carve(func() -> void:
		s.block(Vector3(0.0, 1.43, 0.0), Vector3(0.5, 0.12, 0.5))
		for side in SIDES:
			s.block(Vector3(0.064 * side, 1.695, 0.150), Vector3(0.092, 0.024, 0.12), Vector3(0.0, 24.0 * side, 3.0 * side))
	)
	for side in SIDES:
		for row in 3:
			for hole in 2:
				s.block(Vector3((0.036 + 0.030 * hole) * side, 1.628 - 0.036 * row, 0.166 - 0.014 * hole - 0.006 * row), Vector3(0.016, 0.018, 0.02), Vector3(0.0, 24.0 * side, 0.0))


static func add_plume(s: Sculpture) -> void:
	s.paint(Surface.FUR, PLUME)
	s.melt(0.02)
	s.path(
		[Vector3(0.0, 1.85, 0.03), Vector3(0.0, 2.00, 0.03), Vector3(0.0, 2.07, -0.07), Vector3(0.0, 2.00, -0.20), Vector3(0.0, 1.82, -0.27), Vector3(0.0, 1.64, -0.27)],
		[0.024, 0.052, 0.068, 0.066, 0.050, 0.014]
	)
	s.melt(0.0)
