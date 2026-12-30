extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SHELL := Color(0.030, 0.090, 0.100)
const DARK_SHELL := Color(0.040, 0.060, 0.075)
const EDGE := Color(0.36, 0.25, 0.10)
const LEG := Color(0.075, 0.070, 0.080)
const EYE := Color(1.0, 0.42, 0.12)
const HIP_HEIGHT := 0.34
const LEG_SWING := 0.5
const LEG_PAIRS := 3


func build(s: Sculpture) -> void:
	s.cell = 0.0125
	s.triangles = 1200
	for pair in LEG_PAIRS:
		for side in SIDES:
			_add_leg(s, pair, side)
	s.bob_with_steps()
	_add_shell(s)
	_add_head(s)


func get_look() -> Dictionary:
	return {"brightness": 1.65, "rim_strength": 0.9, "rim_color": Color(0.50, 0.74, 0.70), "eye_glow": 1.6}


func _add_leg(s: Sculpture, pair: int, side: float) -> void:
	var turn := 1.0 if pair % 2 == 0 else -1.0
	var ahead: float = [0.75, -0.05, -0.75][pair]
	var out := Vector3(cos(ahead) * side, 0.0, sin(ahead))
	var root := Vector3(0.20 * side, HIP_HEIGHT, 0.26 - 0.26 * pair)
	var knee := root + out * 0.26 + Vector3.UP * 0.12
	var foot := root + out * 0.42 - Vector3.UP * (HIP_HEIGHT - 0.03)
	s.swing_from(HIP_HEIGHT, LEG_SWING * side * turn)
	s.paint(Surface.LEATHER, LEG)
	s.melt(0.008)
	s.path([root, knee, foot], [0.058, 0.048, 0.026])
	s.melt(0.0)
	s.limb(foot, foot + out * 0.11 - Vector3.UP * 0.01, 0.020, 0.004)
	for barb in 2:
		var place := knee.lerp(foot, 0.30 + 0.34 * barb)
		s.limb(place, place + out * 0.085 + Vector3.UP * 0.020, 0.018, 0.003)
	s.stop_moving()


func _add_shell(s: Sculpture) -> void:
	s.paint(Surface.LEATHER, DARK_SHELL)
	s.melt(0.02)
	s.egg(Vector3(0.0, 0.36, -0.10), Vector3(0.300, 0.150, 0.420))
	s.paint(Surface.METAL, SHELL, 0.7)
	s.melt(0.0)
	for side in SIDES:
		s.egg(Vector3(0.130 * side, 0.440, -0.180), Vector3(0.205, 0.220, 0.410), Vector3(-7.0, 5.0 * side, -9.0 * side))
	s.melt(0.004)
	for side in SIDES:
		for ridge in 3:
			var x := 0.080 + 0.085 * ridge
			s.paint(Surface.METAL, SHELL.darkened(0.35))
			s.path(
				[Vector3(x * side, 0.640 - 0.040 * ridge, 0.080), Vector3((x + 0.030) * side, 0.655 - 0.050 * ridge, -0.200), Vector3(x * 0.8 * side, 0.530 - 0.045 * ridge, -0.470)],
				[0.012, 0.020, 0.008]
			)
	s.melt(0.012)
	s.paint(Surface.METAL, DARK_SHELL)
	s.egg(Vector3(0.0, 0.465, 0.250), Vector3(0.285, 0.170, 0.165), Vector3(12.0, 0.0, 0.0))
	s.melt(0.0)
	s.paint(Surface.METAL, EDGE)
	s.path([Vector3(-0.265, 0.420, 0.200), Vector3(-0.150, 0.580, 0.140), Vector3(0.0, 0.620, 0.115), Vector3(0.150, 0.580, 0.140), Vector3(0.265, 0.420, 0.200)], [0.012, 0.022, 0.024, 0.022, 0.012])
	s.egg(Vector3(0.0, 0.625, 0.235), Vector3(0.070, 0.022, 0.058), Vector3(16.0, 0.0, 0.0))


func _add_head(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(Surface.METAL, DARK_SHELL.lightened(0.05))
	s.melt(0.012)
	s.egg(Vector3(0.0, 0.370, 0.440), Vector3(0.170, 0.095, 0.125))
	s.melt(0.0)
	s.paint(Surface.BONE, EDGE.darkened(0.1))
	for tooth in 5:
		var angle := (tooth - 2) * 0.42
		var root := Vector3(sin(angle) * 0.130, 0.355, 0.440 + cos(angle) * 0.095)
		s.limb(root, root + Vector3(sin(angle) * 0.090, 0.010, cos(angle) * 0.090), 0.030, 0.006)
	s.path([Vector3(0.0, 0.440, 0.470), Vector3(0.0, 0.600, 0.560), Vector3(0.0, 0.740, 0.500)], [0.042, 0.030, 0.005])
	for side in SIDES:
		s.path([Vector3(0.100 * side, 0.320, 0.500), Vector3(0.190 * side, 0.280, 0.640), Vector3(0.060 * side, 0.250, 0.740)], [0.036, 0.030, 0.004])
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.118 * side, 0.420, 0.505), Vector3(0.026, 0.020, 0.022))
	s.refine(1.0)
