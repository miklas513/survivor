extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const BONE := Color(0.70, 0.63, 0.48)
const OLD_BONE := Color(0.42, 0.35, 0.26)
const HORN := Color(0.17, 0.14, 0.13)
const HOLLOW := Color(0.015, 0.018, 0.030)
const FIRE := Color(0.36, 0.46, 0.57)
const PALE_FIRE := Color(0.075, 0.23, 0.52)
const MIDDLE := Vector3(0.0, 1.20, 0.05)
const FLIGHT_HEIGHT := 1.2
const FLAP := 0.34
const SWAY := 0.12
const STILL_SHARE := 0.2
const TONGUES := 9
const VERTEBRAE := 5


func build(s: Sculpture) -> void:
	s.cell = 0.0125
	s.triangles = 1340
	s.bob_with_steps()
	_add_skull(s)
	_add_jaw(s)
	_add_horns(s)
	_add_spine(s)
	_add_flames(s)


func get_look() -> Dictionary:
	return {"brightness": 1.65, "rim_strength": 1.0, "rim_color": Color(0.46, 0.68, 1.0), "eye_glow": 1.05}


func _add_skull(s: Sculpture) -> void:
	s.refine(1.3)
	s.paint(Surface.BONE, BONE)
	s.melt(0.035)
	s.egg(MIDDLE + Vector3(0.0, 0.060, -0.030), Vector3(0.235, 0.215, 0.260))
	s.egg(MIDDLE + Vector3(0.0, -0.060, 0.130), Vector3(0.155, 0.120, 0.110))
	for side in SIDES:
		s.limb(MIDDLE + Vector3(0.030 * side, 0.065, 0.225), MIDDLE + Vector3(0.190 * side, 0.095, 0.130), 0.034, 0.026)
		s.egg(MIDDLE + Vector3(0.165 * side, -0.060, 0.125), Vector3(0.050, 0.036, 0.070))
	s.melt(0.006)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(MIDDLE + Vector3(0.088 * side, 0.005, 0.235), Vector3(0.062, 0.050, 0.090), Vector3(0.0, 0.0, 16.0 * side))
			s.egg(MIDDLE + Vector3(0.017 * side, -0.075, 0.245), Vector3(0.014, 0.032, 0.040), Vector3(0.0, 0.0, 12.0 * side))
		s.limb(MIDDLE + Vector3(0.05, 0.26, 0.10), MIDDLE + Vector3(0.15, 0.10, 0.20), 0.016, 0.006)
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, PALE_FIRE)
	for side in SIDES:
		s.egg(MIDDLE + Vector3(0.086 * side, 0.004, 0.176), Vector3(0.022, 0.017, 0.016))
	s.paint(Surface.BONE, BONE)
	for tooth in 6:
		var place := MIDDLE + Vector3(0.034 * (tooth - 2.5), -0.150, 0.220 - 0.010 * absf(tooth - 2.5))
		s.limb(place, place + Vector3(0.0, -0.050 - 0.02 * (tooth % 2), 0.004), 0.014, 0.005)


func _add_jaw(s: Sculpture) -> void:
	s.paint(Surface.BONE, OLD_BONE)
	s.melt(0.012)
	var chin := MIDDLE + Vector3(0.012, -0.300, 0.150)
	for side in SIDES:
		s.path([MIDDLE + Vector3(0.150 * side, -0.090, 0.020), MIDDLE + Vector3(0.130 * side, -0.230, 0.050), chin + Vector3(0.050 * side, 0.0, 0.0)], [0.032, 0.036, 0.040])
	s.melt(0.0)
	s.paint(Surface.BONE, BONE)
	for tooth in 5:
		var place := chin + Vector3(0.030 * (tooth - 2), 0.022, 0.026 - 0.006 * absf(tooth - 2))
		s.limb(place, place + Vector3(0.0, 0.046, 0.004), 0.012, 0.004)
	s.refine(1.0)


func _add_horns(s: Sculpture) -> void:
	s.paint(Surface.BONE, HORN)
	for side in SIDES:
		var root := MIDDLE + Vector3(0.175 * side, 0.150, 0.020)
		var line: Array[Vector3] = [root, root + Vector3(0.130 * side, 0.050, 0.020), root + Vector3(0.200 * side, 0.170, 0.060)]
		var wide: Array[float] = [0.056, 0.044, 0.030]
		if side > 0.0:
			line.append(root + Vector3(0.170 * side, 0.330, 0.120))
			wide.append(0.004)
		s.path(line, wide)


func _add_spine(s: Sculpture) -> void:
	for bone in VERTEBRAE:
		var share := bone / float(VERTEBRAE - 1)
		s.paint(Surface.BONE, OLD_BONE if bone % 2 == 0 else BONE)
		s.egg(MIDDLE + Vector3(0.02 * sin(bone * 2.0), -0.190 - 0.090 * bone, -0.130 - 0.045 * bone), Vector3(0.052, 0.040, 0.050) * (1.0 - 0.45 * share))


func _add_flames(s: Sculpture) -> void:
	for tongue in TONGUES:
		var share := tongue / float(TONGUES - 1) - 0.5
		var is_tall := tongue % 2 == 0
		s.stop_moving()
		if absf(share) < STILL_SHARE:
			s.swing_from(FLIGHT_HEIGHT, SWAY)
		else:
			s.flap_from(FLIGHT_HEIGHT, FLAP)
		var root := MIDDLE + Vector3(share * 0.42, 0.170 - absf(share) * 0.30, -0.080 - 0.055 * (tongue % 3))
		var tall := (0.50 if is_tall else 0.30) - absf(share) * 0.30 + 0.06 * sin(tongue * 2.7)
		var sway := 0.055 * sin(tongue * 2.1 + 0.6)
		var line: Array[Vector3] = [
			root,
			root + Vector3(share * 0.26 + sway, tall * 0.34, -0.060),
			root + Vector3(share * 0.44 - sway, tall * 0.70, -0.170),
			root + Vector3(share * 0.52 + sway * 1.8, tall * 1.15, -0.360),
		]
		var girth := 1.0 if is_tall else 0.72
		var wide: Array[float] = [0.066 * girth, 0.054 * girth, 0.027 * girth, 0.003]
		s.melt(0.006)
		for step in line.size() - 1:
			s.paint(Surface.FIRE, FIRE, 1.0 - 0.36 * step)
			s.limb(line[step], line[step + 1], wide[step], wide[step + 1], 0.75)
	s.melt(0.0)
	s.stop_moving()
