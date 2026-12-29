extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const FUR := Color(0.33, 0.25, 0.20)
const BELLY := Color(0.46, 0.36, 0.29)
const SKIN := Color(0.62, 0.36, 0.33)
const SCAB := Color(0.42, 0.07, 0.06)
const TOOTH := Color(0.80, 0.70, 0.42)
const HOLLOW := Color(0.04, 0.02, 0.02)
const EYE := Color(1.0, 0.16, 0.10)
const HIP_HEIGHT := 0.34
const FRONT := 0.24
const BACK := -0.24


func build(s: Sculpture) -> void:
	s.cell = 0.0125
	s.triangles = 1000
	s.scale_everything(1.3)
	for side in SIDES:
		_add_front_leg(s, side)
		_add_back_leg(s, side)
	s.bob_with_steps()
	_add_body(s)
	_add_head(s)
	_add_tail(s)


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 0.75, "eye_glow": 1.3}


func _add_paw(s: Sculpture, place: Vector3) -> void:
	s.paint(Surface.SKIN, SKIN)
	for toe in 3:
		s.limb(place, place + Vector3(0.028 * (toe - 1), -0.012, 0.075), 0.020, 0.008)


func _add_front_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, 0.7 * side, FRONT)
	s.melt(0.02)
	s.paint(Surface.FUR, FUR)
	s.limb(Vector3(0.105 * side, 0.33, FRONT), Vector3(0.135 * side, 0.15, FRONT + 0.01), 0.060, 0.034)
	s.paint(Surface.SKIN, SKIN)
	s.limb(Vector3(0.135 * side, 0.15, FRONT + 0.01), Vector3(0.135 * side, 0.030, FRONT + 0.03), 0.028, 0.022)
	_add_paw(s, Vector3(0.135 * side, 0.028, FRONT + 0.035))
	s.stop_moving()


func _add_back_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, -0.7 * side, BACK)
	s.melt(0.025)
	s.paint(Surface.FUR, FUR)
	s.egg(Vector3(0.115 * side, 0.29, BACK + 0.02), Vector3(0.080, 0.130, 0.125))
	s.limb(Vector3(0.140 * side, 0.20, BACK + 0.06), Vector3(0.145 * side, 0.10, BACK - 0.07), 0.045, 0.026)
	s.paint(Surface.SKIN, SKIN)
	s.limb(Vector3(0.145 * side, 0.09, BACK - 0.07), Vector3(0.150 * side, 0.026, BACK + 0.03), 0.026, 0.024)
	_add_paw(s, Vector3(0.150 * side, 0.026, BACK + 0.035))
	s.stop_moving()


func _add_body(s: Sculpture) -> void:
	s.paint(Surface.FUR, FUR, 1.3)
	s.melt(0.05)
	s.egg(Vector3(0.0, 0.40, -0.16), Vector3(0.190, 0.190, 0.230))
	s.egg(Vector3(0.0, 0.43, 0.08), Vector3(0.165, 0.165, 0.210))
	s.limb(Vector3(0.0, 0.42, 0.20), Vector3(0.0, 0.42, 0.36), 0.120, 0.092)
	s.melt(0.012)
	for tuft in 5:
		var root := Vector3(0.0, 0.575 - 0.012 * tuft, 0.12 - 0.09 * tuft)
		s.limb(root, root + Vector3(0.012 * (tuft % 2), 0.075, -0.075), 0.032, 0.005)
	s.paint(Surface.FUR, BELLY)
	s.egg(Vector3(0.0, 0.31, 0.02), Vector3(0.115, 0.090, 0.250))
	s.paint(Surface.SKIN, SCAB)
	s.egg(Vector3(0.125, 0.47, -0.12), Vector3(0.040, 0.052, 0.075))
	s.melt(0.0)


func _add_head(s: Sculpture) -> void:
	s.refine(1.6)
	s.paint(Surface.FUR, FUR.lightened(0.04))
	s.melt(0.025)
	s.egg(Vector3(0.0, 0.44, 0.41), Vector3(0.100, 0.092, 0.115))
	s.limb(Vector3(0.0, 0.43, 0.48), Vector3(0.0, 0.395, 0.635), 0.064, 0.028)
	s.melt(0.01)
	s.paint(Surface.SKIN, SKIN)
	s.egg(Vector3(0.0, 0.400, 0.660), Vector3(0.020, 0.017, 0.016))
	for side in SIDES:
		s.egg(Vector3(0.095 * side, 0.535, 0.350), Vector3(0.055, 0.062, 0.016), Vector3(0.0, 26.0 * side, -24.0 * side))
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.062 * side, 0.462, 0.482), Vector3(0.020, 0.016, 0.026))
		s.block(Vector3(0.0, 0.368, 0.600), Vector3(0.060, 0.022, 0.100), Vector3(12.0, 0.0, 0.0))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.060 * side, 0.462, 0.476), Vector3(0.013, 0.011, 0.014))
	s.paint(Surface.BONE, TOOTH)
	for side in SIDES:
		s.limb(Vector3(0.010 * side, 0.388, 0.640), Vector3(0.010 * side, 0.338, 0.638), 0.010, 0.006)
	s.refine(1.0)


func _add_tail(s: Sculpture) -> void:
	s.paint(Surface.SKIN, SKIN)
	s.melt(0.012)
	s.path(
		[Vector3(0.0, 0.37, -0.36), Vector3(0.03, 0.22, -0.50), Vector3(0.10, 0.12, -0.64), Vector3(0.08, 0.10, -0.80), Vector3(-0.05, 0.13, -0.92)],
		[0.042, 0.032, 0.024, 0.017, 0.006]
	)
	s.melt(0.0)
