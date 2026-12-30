extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SHELL := Color(0.33, 0.095, 0.055)
const DARK_SHELL := Color(0.13, 0.055, 0.045)
const BELLY := Color(0.50, 0.35, 0.18)
const WING := Color(0.68, 0.60, 0.44)
const VEIN := Color(0.24, 0.12, 0.08)
const EYE := Color(1.0, 0.72, 0.20)
const FLIGHT_HEIGHT := 1.28
const FLAP := 0.62
const ABDOMEN: Array[Vector3] = [Vector3(0.0, 1.16, -0.06), Vector3(0.0, 1.13, -0.28), Vector3(0.0, 1.05, -0.52), Vector3(0.0, 0.98, -0.74)]
const ABDOMEN_RADII: Array[float] = [0.120, 0.115, 0.085, 0.030]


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
	return {"brightness": 1.8, "rim_strength": 0.9, "rim_color": Color(0.90, 0.70, 0.46), "eye_glow": 1.5}


func _add_body(s: Sculpture) -> void:
	s.paint(Surface.LEATHER, SHELL)
	s.melt(0.02)
	s.path(ABDOMEN, ABDOMEN_RADII)
	s.egg(Vector3(0.0, 1.190, 0.080), Vector3(0.140, 0.145, 0.180), Vector3(-8.0, 0.0, 0.0))
	s.paint(Surface.LEATHER, BELLY)
	s.limb(Vector3(0.0, 1.080, 0.080), Vector3(0.0, 1.030, -0.420), 0.080, 0.050)
	s.melt(0.006)
	s.paint(Surface.LEATHER, DARK_SHELL)
	for band in 5:
		var share := band / 4.0
		var place := ABDOMEN[0].lerp(ABDOMEN[3], 0.18 + share * 0.62)
		var wide := lerpf(0.126, 0.066, share)
		s.hoop(place, Vector2(wide, wide), 0.014, Vector3(-78.0, 0.0, 0.0))
	s.melt(0.010)
	s.paint(Surface.METAL, DARK_SHELL)
	s.egg(Vector3(0.0, 1.270, 0.110), Vector3(0.150, 0.095, 0.170), Vector3(-10.0, 0.0, 0.0))
	s.melt(0.0)
	s.blade(Vector3(0.0, 1.310, 0.060), Vector3(0.0, 1.430, -0.030), 0.170, 0.036, Vector3.RIGHT, 0.9)


func _add_head(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(Surface.LEATHER, SHELL.darkened(0.15))
	s.melt(0.015)
	s.egg(Vector3(0.0, 1.190, 0.300), Vector3(0.100, 0.130, 0.095), Vector3(-14.0, 0.0, 0.0))
	s.melt(0.0)
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.082 * side, 1.245, 0.330), Vector3(0.036, 0.048, 0.038))
	s.paint(Surface.BONE, DARK_SHELL)
	for side in SIDES:
		s.path([Vector3(0.050 * side, 1.110, 0.360), Vector3(0.090 * side, 1.030, 0.420), Vector3(0.020 * side, 0.960, 0.430)], [0.036, 0.030, 0.005])
		s.path([Vector3(0.035 * side, 1.300, 0.340), Vector3(0.110 * side, 1.470, 0.480), Vector3(0.200 * side, 1.470, 0.700)], [0.018, 0.016, 0.005])
	s.refine(1.0)


func _add_legs(s: Sculpture, side: float) -> void:
	s.melt(0.006)
	s.paint(Surface.LEATHER, SHELL.darkened(0.25))
	s.path([Vector3(0.100 * side, 1.130, -0.060), Vector3(0.260 * side, 1.420, -0.420)], [0.050, 0.060])
	s.paint(Surface.LEATHER, DARK_SHELL)
	s.path([Vector3(0.260 * side, 1.420, -0.420), Vector3(0.300 * side, 1.000, -0.620), Vector3(0.320 * side, 0.800, -0.760)], [0.044, 0.024, 0.006])
	for leg in 2:
		var root := Vector3(0.090 * side, 1.100, 0.170 - 0.160 * leg)
		var knee := root + Vector3(0.150 * side, -0.030, 0.050 - 0.080 * leg)
		s.path([root, knee, knee + Vector3(0.010 * side, -0.200, 0.050)], [0.030, 0.026, 0.006])
	s.melt(0.0)
	s.paint(Surface.BONE, BELLY)
	for barb in 3:
		var place := Vector3(0.260 * side, 1.420, -0.420).lerp(Vector3(0.300 * side, 1.000, -0.620), 0.30 + 0.25 * barb)
		s.limb(place, place + Vector3(0.010 * side, 0.020, -0.075), 0.018, 0.003)


func _add_wings(s: Sculpture, side: float) -> void:
	for wing: Array in [[Vector3(0.88, 1.480, -0.020), 0.110], [Vector3(0.74, 1.400, -0.420), 0.150]]:
		var root := Vector3(0.080 * side, 1.330, 0.040)
		var tip := Vector3(wing[0].x * side, wing[0].y, wing[0].z)
		s.paint(Surface.MEMBRANE, WING)
		s.melt(0.008)
		s.limb(root, root.lerp(tip, 0.82), 0.034, wing[1], 0.13, Vector3.UP)
		s.paint(Surface.LEATHER, VEIN)
		s.path([root + Vector3(0.0, 0.0, 0.02), root.lerp(tip, 0.55) + Vector3(0.0, 0.014, wing[1] * 0.80), tip], [0.026, 0.019, 0.007])
	s.melt(0.0)
