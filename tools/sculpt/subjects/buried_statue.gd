extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const GRANITE := Color(0.50, 0.460, 0.400)
const DARK := Color(0.22, 0.20, 0.185)
const SAND := Color(0.135, 0.110, 0.085)
const HOLLOW := Color(0.05, 0.035, 0.03)


func build(s: Sculpture) -> void:
	s.cell = 0.026
	s.triangles = 900
	s.texture_size = 512
	s.place(Transform3D(Basis.from_euler(Vector3(-0.72, 0.16, 0.26)), Vector3(0.0, 0.17, 0.0)))
	_add_face(s)
	_add_nemes(s)
	s.reset_place()
	s.melt(0.10)
	s.paint(Surface.SNOW, SAND, 0.5)
	s.egg(Vector3(0.10, -0.06, 0.10), Vector3(0.90, 0.13, 0.66))
	s.egg(Vector3(-0.40, -0.04, -0.40), Vector3(0.55, 0.12, 0.42))
	s.melt(0.0)


func get_shader() -> String:
	return "scenery_sculpted"


func _add_face(s: Sculpture) -> void:
	s.refine(1.3)
	s.paint(Surface.STONE, GRANITE, 0.3)
	s.melt(0.04)
	s.egg(Vector3(0.0, 0.0, 0.0), Vector3(0.400, 0.520, 0.400))
	s.egg(Vector3(0.0, -0.330, 0.120), Vector3(0.270, 0.220, 0.260))
	s.limb(Vector3(0.0, 0.130, 0.390), Vector3(0.0, -0.090, 0.450), 0.045, 0.080)
	for side in SIDES:
		s.limb(Vector3(0.060 * side, 0.200, 0.380), Vector3(0.300 * side, 0.180, 0.270), 0.045, 0.034)
		s.egg(Vector3(0.160 * side, 0.090, 0.340), Vector3(0.090, 0.040, 0.050))
	s.limb(Vector3(-0.110, -0.230, 0.345), Vector3(0.110, -0.230, 0.345), 0.040, 0.040)
	s.limb(Vector3(-0.085, -0.290, 0.340), Vector3(0.085, -0.290, 0.340), 0.042, 0.042)
	s.melt(0.010)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.block(Vector3(0.40, -0.30, 0.30), Vector3(0.22, 0.24, 0.20), Vector3(18.0, 34.0, 22.0))
		for side in SIDES:
			s.egg(Vector3(0.160 * side, 0.085, 0.400), Vector3(0.085, 0.032, 0.060), Vector3(0.0, 0.0, 8.0 * side))
		s.block(Vector3(0.0, -0.258, 0.400), Vector3(0.20, 0.012, 0.06))
	)
	s.melt(0.0)
	s.refine(1.0)


func _add_nemes(s: Sculpture) -> void:
	s.paint(Surface.STONE, DARK, 0.35)
	s.melt(0.03)
	s.egg(Vector3(0.0, 0.20, -0.10), Vector3(0.500, 0.440, 0.400))
	s.melt(0.0)
	s.block(Vector3(0.0, 0.300, 0.300), Vector3(0.720, 0.110, 0.180), Vector3(-24.0, 0.0, 0.0), 0.92, 0.02)
	for side in SIDES:
		for stripe in 6:
			if side > 0.0 and stripe > 3:
				continue
			s.paint(Surface.STONE, GRANITE.darkened(0.12) if stripe % 2 == 0 else DARK, 0.35)
			var wide := 0.200 + 0.035 * stripe
			s.block(Vector3((0.420 + 0.5 * wide) * side, 0.230 - 0.135 * stripe, 0.050), Vector3(wide, 0.122, 0.300), Vector3(0.0, 0.0, 7.0 * side), 0.94, 0.02)
