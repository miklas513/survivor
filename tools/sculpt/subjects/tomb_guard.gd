extends "res://tools/sculpt/parts/armored_knight.gd"

const EAR := Color(0.055, 0.050, 0.070)
const SHIELD := Color(0.055, 0.110, 0.300)


func _init() -> void:
	steel = Color(0.055, 0.120, 0.360)
	trim = Color(0.52, 0.35, 0.12)
	cloth = Color(0.300, 0.265, 0.215)
	glow = Color(0.36, 0.95, 0.80)
	blade = Color(0.54, 0.44, 0.28)
	size = 1.24
	triangles = 1800


func add_head(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(Surface.LEATHER, EAR)
	s.melt(0.020)
	s.limb(Vector3(0.0, 1.50, 0.0), Vector3(0.0, 1.68, 0.03), 0.105, 0.110)
	s.egg(Vector3(0.0, 1.735, 0.040), Vector3(0.118, 0.118, 0.135))
	s.limb(Vector3(0.0, 1.720, 0.120), Vector3(0.0, 1.650, 0.340), 0.078, 0.036)
	s.melt(0.008)
	for side in SIDES:
		s.limb(Vector3(0.072 * side, 1.800, 0.000), Vector3(0.110 * side, 2.170, -0.040), 0.062, 0.008, 0.45, Vector3(0.3 * side, 0.0, 1.0))
	s.melt(0.004)
	s.paint(Surface.METAL, trim)
	s.hoop(Vector3(0.0, 1.785, 0.030), Vector2(0.116, 0.132), 0.020, Vector3(-12.0, 0.0, 0.0))
	s.limb(Vector3(0.0, 1.850, 0.080), Vector3(0.0, 1.705, 0.300), 0.026, 0.012)
	s.skirt(Vector3(0.0, 1.420, 0.010), Vector3(0.0, 1.600, 0.0), 0.260, 0.125, 0.86, Vector2(12.0, 0.016))
	s.paint(Surface.CLOTH, cloth, 1.2)
	for side in SIDES:
		s.limb(Vector3(0.130 * side, 1.720, 0.000), Vector3(0.170 * side, 1.400, 0.090), 0.062, 0.050, 0.6, Vector3(0.0, 0.0, 1.0))
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.066 * side, 1.735, 0.155), Vector3(0.034, 0.018, 0.034), Vector3(0.0, 0.0, 18.0 * side))
	)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.064 * side, 1.734, 0.138), Vector3(0.017, 0.010, 0.012))
	s.refine(1.0)


func add_weapons(s: Sculpture) -> void:
	_add_tall_shield(s)
	_add_khopesh(s)


func _add_tall_shield(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, arm_swing * 0.35)
	var middle := Vector3(-0.44, 0.98, 0.31)
	var turn := Vector3(0.0, -16.0, 0.0)
	s.paint(Surface.METAL, trim)
	s.block(middle + Vector3(0.0, -0.10, 0.0), Vector3(0.42, 0.72, 0.050), turn, 0.96, 0.02)
	s.limb(middle + Vector3(0.0, 0.26, -0.022), middle + Vector3(0.0, 0.26, 0.022), 0.205, 0.205)
	s.paint(Surface.LEATHER, SHIELD)
	s.block(middle + Vector3(-0.006, -0.10, 0.022), Vector3(0.34, 0.66, 0.045), turn, 0.96, 0.02)
	s.paint(Surface.METAL, blade)
	s.path([middle + Vector3(-0.150, 0.10, 0.085), middle + Vector3(-0.020, 0.20, 0.060), middle + Vector3(0.120, 0.10, 0.015)], [0.010, 0.022, 0.010])
	s.path([middle + Vector3(-0.150, 0.10, 0.085), middle + Vector3(-0.020, 0.02, 0.060), middle + Vector3(0.120, 0.10, 0.015)], [0.010, 0.018, 0.010])
	s.limb(middle + Vector3(-0.020, 0.04, 0.060), middle + Vector3(-0.050, -0.32, 0.066), 0.020, 0.010)
	s.paint(Surface.GLOW, glow)
	s.egg(middle + Vector3(-0.018, 0.105, 0.066), Vector3(0.028, 0.028, 0.014))
	s.stop_moving()


func _add_khopesh(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing)
	var up := Vector3(0.16, 0.86, 0.40).normalized()
	var ahead := Vector3(0.0, -0.42, 0.90).normalized()
	s.paint(Surface.LEATHER, GRIP)
	s.limb(HAND - up * 0.18, HAND + up * 0.14, 0.026, 0.026)
	s.paint(Surface.METAL, blade)
	s.melt(0.004)
	var line: Array[Vector3] = [HAND + up * 0.14, HAND + up * 0.42, HAND + up * 0.62 + ahead * 0.16, HAND + up * 0.88 + ahead * 0.19, HAND + up * 1.10 + ahead * 0.02]
	s.path(line, [0.028, 0.036, 0.072, 0.082, 0.010], 0.34, up.cross(ahead))
	s.melt(0.0)
	s.paint(Surface.METAL, trim)
	s.hoop(HAND + up * 0.15, Vector2(0.040, 0.040), 0.016, Vector3(24.0, 0.0, -10.0))
	s.stop_moving()


func get_look() -> Dictionary:
	return {"brightness": 1.7, "rim_strength": 0.9, "rim_color": Color(0.70, 0.78, 0.96), "eye_glow": 1.7}
