extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SKIN := Color(0.62, 0.70, 0.50)
const HAIR := Color(0.55, 0.26, 0.10)
const LEAF := Color(0.24, 0.44, 0.13)
const WING := Color(0.40, 0.74, 0.70)
const LANTERN := Color(0.86, 1.0, 0.45)
const HOLLOW := Color(0.03, 0.04, 0.03)
const FLIGHT_HEIGHT := 1.35
const FLAP_AMPLITUDE := 0.6


func build(s: Sculpture) -> void:
	s.cell = 0.0115
	s.triangles = 1100
	s.bob_with_steps()
	_add_body(s)
	_add_head(s)
	for side in SIDES:
		_add_arm(s, side)
	s.paint(Surface.GLOW, LANTERN)
	s.egg(Vector3(0.0, 1.29, 0.17), Vector3(0.062, 0.062, 0.062))
	s.flap_from(FLIGHT_HEIGHT, FLAP_AMPLITUDE)
	for side in SIDES:
		_add_wings(s, side)
	s.stop_moving()


func _add_body(s: Sculpture) -> void:
	s.paint(Surface.SKIN, SKIN, 0.4)
	s.melt(0.02)
	for side in SIDES:
		s.path([Vector3(0.035 * side, 1.20, 0.0), Vector3(0.042 * side, 1.06, 0.015), Vector3(0.036 * side, 0.93, -0.03)], [0.034, 0.025, 0.012])
	s.egg(Vector3(0.0, 1.37, 0.0), Vector3(0.068, 0.095, 0.052))
	s.limb(Vector3(0.0, 1.44, 0.0), Vector3(0.0, 1.52, 0.01), 0.024, 0.022)
	s.paint(Surface.MOSS, LEAF)
	s.melt(0.008)
	s.skirt(Vector3(0.0, 1.12, 0.0), Vector3(0.0, 1.39, 0.0), 0.125, 0.066, 0.85, Vector2(8.0, 0.025))
	for leaf in 6:
		var angle := TAU * leaf / 6.0
		var out := Vector3(cos(angle), 0.0, sin(angle) * 0.85)
		s.limb(out * 0.085 + Vector3.UP * 1.19, out * 0.120 + Vector3.UP * (1.05 - 0.03 * (leaf % 2)), 0.040, 0.006, 0.4, out)
	s.melt(0.0)


func _add_head(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(Surface.SKIN, SKIN, 0.4)
	s.melt(0.012)
	s.egg(Vector3(0.0, 1.615, 0.015), Vector3(0.074, 0.092, 0.080))
	s.egg(Vector3(0.0, 1.555, 0.040), Vector3(0.036, 0.034, 0.040))
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.032 * side, 1.612, 0.096), Vector3(0.022, 0.017, 0.022), Vector3(0.0, 0.0, 14.0 * side))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, LANTERN.darkened(0.3))
	for side in SIDES:
		s.egg(Vector3(0.032 * side, 1.611, 0.080), Vector3(0.010, 0.009, 0.008))
	s.paint(Surface.FUR, HAIR)
	s.melt(0.02)
	s.egg(Vector3(0.0, 1.655, -0.015), Vector3(0.083, 0.078, 0.082))
	s.path([Vector3(0.0, 1.64, -0.06), Vector3(0.0, 1.47, -0.085), Vector3(0.02, 1.25, -0.095)], [0.075, 0.068, 0.012], 0.6)
	for side in SIDES:
		s.path([Vector3(0.066 * side, 1.66, 0.045), Vector3(0.082 * side, 1.53, 0.045), Vector3(0.075 * side, 1.38, 0.070)], [0.025, 0.025, 0.007])
	s.melt(0.0)
	s.paint(Surface.BARK, HAIR.darkened(0.3), 0.3)
	for side in SIDES:
		s.path([Vector3(0.030 * side, 1.71, 0.04), Vector3(0.075 * side, 1.85, 0.07), Vector3(0.150 * side, 1.93, 0.08)], [0.010, 0.008, 0.007])
	s.paint(Surface.GLOW, LANTERN)
	for side in SIDES:
		s.egg(Vector3(0.158 * side, 1.935, 0.08), Vector3(0.018, 0.018, 0.018))
	s.refine(1.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.paint(Surface.SKIN, SKIN, 0.4)
	s.melt(0.01)
	s.path([Vector3(0.068 * side, 1.43, 0.0), Vector3(0.115 * side, 1.31, 0.045), Vector3(0.048 * side, 1.265, 0.145)], [0.024, 0.018, 0.017])
	s.melt(0.0)


func _add_wings(s: Sculpture, side: float) -> void:
	s.paint(Surface.WING, WING)
	s.egg(Vector3(0.355 * side, 1.565, -0.075), Vector3(0.150, 0.315, 0.016), Vector3(0.0, 0.0, -58.0 * side))
	s.egg(Vector3(0.265 * side, 1.260, -0.085), Vector3(0.115, 0.225, 0.016), Vector3(0.0, 0.0, -122.0 * side))
	s.paint(Surface.BARK, HAIR.darkened(0.35), 0.3)
	s.limb(Vector3(0.04 * side, 1.42, -0.06), Vector3(0.62 * side, 1.775, -0.075), 0.017, 0.007)
