extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SHELL := Color(0.27, 0.20, 0.17)
const FUR := Color(0.36, 0.29, 0.22)
const BLOOD := Color(0.46, 0.035, 0.03)
const DARK_BLOOD := Color(0.20, 0.03, 0.035)
const WING := Color(0.60, 0.56, 0.44)
const VEIN := Color(0.30, 0.24, 0.19)
const LEG := Color(0.17, 0.13, 0.12)
const NEEDLE := Color(0.64, 0.54, 0.38)
const EYE := Color(1.0, 0.32, 0.10)
const FLIGHT_HEIGHT := 1.30
const FLAP := 0.62
const ABDOMEN: Array[Vector3] = [Vector3(0.0, 1.17, -0.13), Vector3(0.0, 1.06, -0.30), Vector3(0.0, 0.95, -0.44), Vector3(0.0, 0.87, -0.60)]
const ABDOMEN_RADII: Array[float] = [0.095, 0.158, 0.142, 0.050]


func build(s: Sculpture) -> void:
	s.cell = 0.0135
	s.triangles = 1350
	s.bob_with_steps()
	_add_body(s)
	_add_head(s)
	for side in SIDES:
		_add_legs(s, side)
	s.flap_from(FLIGHT_HEIGHT, FLAP)
	for side in SIDES:
		_add_wings(s, side)
	s.stop_moving()


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 0.9, "rim_color": Color(0.74, 0.76, 0.56), "eye_glow": 1.6}


func _add_body(s: Sculpture) -> void:
	s.paint(Surface.FUR, FUR, 1.3)
	s.melt(0.03)
	s.egg(Vector3(0.0, 1.250, 0.010), Vector3(0.145, 0.150, 0.180), Vector3(18.0, 0.0, 0.0))
	s.paint(Surface.SKIN, BLOOD, 0.7)
	s.melt(0.02)
	s.path(ABDOMEN, ABDOMEN_RADII)
	s.melt(0.006)
	s.paint(Surface.LEATHER, DARK_BLOOD)
	for band in 4:
		var share := band / 3.0
		var place := ABDOMEN[0].lerp(ABDOMEN[3], 0.16 + share * 0.66)
		var wide: float = [0.128, 0.166, 0.148, 0.098][band]
		s.hoop(place, Vector2(wide, wide), 0.017, Vector3(-58.0, 0.0, 0.0))
	s.melt(0.0)
	s.paint(Surface.BONE, LEG)
	s.limb(ABDOMEN[3], ABDOMEN[3] + Vector3(0.0, -0.06, -0.10), 0.034, 0.004)


func _add_head(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(Surface.LEATHER, SHELL)
	s.melt(0.015)
	s.limb(Vector3(0.0, 1.230, 0.130), Vector3(0.0, 1.200, 0.235), 0.060, 0.080)
	s.egg(Vector3(0.0, 1.195, 0.260), Vector3(0.088, 0.086, 0.088))
	s.melt(0.0)
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.066 * side, 1.222, 0.292), Vector3(0.036, 0.046, 0.038))
	s.paint(Surface.BONE, NEEDLE)
	s.path([Vector3(0.0, 1.170, 0.320), Vector3(0.0, 1.060, 0.460), Vector3(0.0, 0.900, 0.600)], [0.030, 0.020, 0.004])
	s.paint(Surface.LEATHER, LEG)
	for side in SIDES:
		s.path([Vector3(0.030 * side, 1.165, 0.320), Vector3(0.070 * side, 1.120, 0.400), Vector3(0.060 * side, 1.030, 0.450)], [0.020, 0.018, 0.005])
		s.path([Vector3(0.035 * side, 1.270, 0.300), Vector3(0.090 * side, 1.390, 0.370), Vector3(0.150 * side, 1.420, 0.470)], [0.018, 0.018, 0.010])
	s.refine(1.0)


func _add_legs(s: Sculpture, side: float) -> void:
	s.paint(Surface.LEATHER, LEG)
	s.melt(0.006)
	for leg in 3:
		var turn := 0.75 - 0.80 * leg
		var out := Vector3(cos(turn) * side, 0.0, sin(turn))
		var root := Vector3(0.080 * side, 1.160, 0.060 - 0.060 * leg)
		var knee := root + out * 0.215 + Vector3.UP * 0.085
		var shin := root + out * 0.300 - Vector3.UP * 0.300
		s.path([root, knee, shin, shin + out * 0.090 - Vector3.UP * 0.230], [0.028, 0.026, 0.020, 0.006])
	s.melt(0.0)


func _add_wings(s: Sculpture, side: float) -> void:
	for wing: Array in [[Vector3(0.86, 1.470, 0.060), 0.120], [Vector3(0.70, 1.400, -0.330), 0.095]]:
		var root := Vector3(0.080 * side, 1.345, 0.030)
		var tip := Vector3(wing[0].x * side, wing[0].y, wing[0].z)
		s.paint(Surface.MEMBRANE, WING)
		s.melt(0.008)
		s.limb(root, root.lerp(tip, 0.80), 0.034, wing[1], 0.13, Vector3.UP)
		s.paint(Surface.LEATHER, VEIN)
		s.path([root + Vector3(0.0, 0.0, 0.02), root.lerp(tip, 0.55) + Vector3(0.0, 0.014, wing[1] * 0.86), tip], [0.026, 0.019, 0.007])
	s.melt(0.0)
