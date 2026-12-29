extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const FEATHERS := Color(0.46, 0.32, 0.20)
const DARK_FEATHERS := Color(0.26, 0.18, 0.12)
const PALE_FEATHERS := Color(0.72, 0.60, 0.43)
const BEAK := Color(0.30, 0.26, 0.22)
const EYE := Color(1.0, 0.68, 0.14)
const PUPIL := Color(0.02, 0.02, 0.02)
const FLIGHT_HEIGHT := 1.5
const FLAP_AMPLITUDE := 0.5
const PRIMARIES := 6


func build(s: Sculpture) -> void:
	s.cell = 0.0135
	s.triangles = 1100
	s.bob_with_steps()
	_add_body(s)
	_add_head(s)
	s.flap_from(FLIGHT_HEIGHT, FLAP_AMPLITUDE)
	for side in SIDES:
		_add_wing(s, side)
	s.stop_moving()


func _add_body(s: Sculpture) -> void:
	s.paint(Surface.FUR, FEATHERS)
	s.melt(0.04)
	s.egg(Vector3(0.0, 1.46, -0.03), Vector3(0.165, 0.200, 0.200), Vector3(28.0, 0.0, 0.0))
	s.paint(Surface.FUR, PALE_FEATHERS)
	s.egg(Vector3(0.0, 1.42, 0.055), Vector3(0.135, 0.165, 0.140), Vector3(20.0, 0.0, 0.0))
	s.paint(Surface.FUR, DARK_FEATHERS)
	s.melt(0.01)
	for feather in 3:
		s.limb(Vector3(0.05 * (feather - 1), 1.40, -0.17), Vector3(0.115 * (feather - 1), 1.31, -0.43), 0.050, 0.030, 0.35, Vector3.UP)
	s.melt(0.0)
	s.paint(Surface.LEATHER, BEAK)
	for side in SIDES:
		s.limb(Vector3(0.07 * side, 1.28, 0.03), Vector3(0.07 * side, 1.23, 0.08), 0.024, 0.018)
		for claw in 3:
			s.limb(Vector3(0.07 * side + 0.018 * (claw - 1), 1.23, 0.08), Vector3(0.07 * side + 0.030 * (claw - 1), 1.185, 0.115), 0.012, 0.004)


func _add_head(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(Surface.FUR, FEATHERS)
	s.melt(0.03)
	s.egg(Vector3(0.0, 1.735, 0.06), Vector3(0.178, 0.148, 0.150))
	for side in SIDES:
		s.limb(Vector3(0.095 * side, 1.835, 0.075), Vector3(0.170 * side, 1.985, 0.030), 0.046, 0.007, 0.6)
	s.paint(Surface.FUR, PALE_FEATHERS)
	s.melt(0.008)
	for side in SIDES:
		s.egg(Vector3(0.076 * side, 1.735, 0.168), Vector3(0.082, 0.088, 0.036), Vector3(0.0, 16.0 * side, 0.0))
	s.paint(Surface.FUR, DARK_FEATHERS)
	for side in SIDES:
		s.limb(Vector3(0.012 * side, 1.765, 0.215), Vector3(0.125 * side, 1.835, 0.165), 0.020, 0.013)
	s.paint(Surface.VOID, PUPIL)
	s.melt(0.004)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.072 * side, 1.738, 0.215), Vector3(0.042, 0.038, 0.030))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.072 * side, 1.738, 0.190), Vector3(0.033, 0.032, 0.018))
	s.paint(Surface.VOID, PUPIL)
	for side in SIDES:
		s.egg(Vector3(0.071 * side, 1.738, 0.205), Vector3(0.014, 0.017, 0.010))
	s.paint(Surface.BONE, BEAK)
	s.path([Vector3(0.0, 1.735, 0.200), Vector3(0.0, 1.690, 0.245), Vector3(0.0, 1.645, 0.232)], [0.021, 0.021, 0.006])
	s.refine(1.0)


func _add_wing(s: Sculpture, side: float) -> void:
	s.melt(0.02)
	s.paint(Surface.FUR, FEATHERS)
	s.path([Vector3(0.12 * side, 1.53, 0.02), Vector3(0.36 * side, 1.56, 0.07), Vector3(0.58 * side, 1.54, 0.02)], [0.075, 0.062, 0.040], 0.5, Vector3.UP)
	s.melt(0.006)
	for feather in PRIMARIES:
		var share := float(feather) / (PRIMARIES - 1)
		var root := Vector3(lerpf(0.17, 0.57, share) * side, 1.535, 0.02)
		var tip := root + Vector3(lerpf(0.0, 0.27, share * share) * side, -0.012, lerpf(-0.30, -0.27, share))
		s.paint(Surface.FUR, DARK_FEATHERS if feather % 2 == 0 else PALE_FEATHERS.darkened(0.15))
		s.limb(root, tip, 0.054, 0.030, 0.30, Vector3.UP)
	s.melt(0.0)
