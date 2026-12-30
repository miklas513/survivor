extends "res://tools/sculpt/parts/armored_knight.gd"

const BONE := Color(0.64, 0.56, 0.42)
const EMBER := Color(1.0, 0.46, 0.10)
const STAKES := 5


func _init() -> void:
	steel = Color(0.31, 0.315, 0.34)
	trim = Color(0.42, 0.28, 0.13)
	cloth = Color(0.17, 0.035, 0.040)
	glow = Color(1.0, 0.56, 0.14)
	blade = Color(0.30, 0.28, 0.30)
	size = 1.24
	triangles = 1850


func add_horns(s: Sculpture) -> void:
	s.paint(Surface.BONE, BONE)
	s.melt(0.008)
	for side in SIDES:
		s.path(
			[Vector3(0.110 * side, 1.780, 0.020), Vector3(0.270 * side, 1.800, -0.030), Vector3(0.370 * side, 1.920, 0.010), Vector3(0.350 * side, 2.080, 0.090), Vector3(0.270 * side, 2.190, 0.140)],
			[0.052, 0.050, 0.040, 0.026, 0.004]
		)
	s.melt(0.0)
	s.paint(Surface.METAL, trim)
	for stake in STAKES:
		var angle := PI * (0.15 + 0.70 * stake / float(STAKES - 1))
		var out := Vector3(cos(angle) * 0.120, 0.0, sin(angle) * 0.130 + 0.030)
		s.limb(out + Vector3.UP * 1.800, out * 1.15 + Vector3.UP * (1.930 + 0.045 * (stake % 2)), 0.024, 0.003)


func add_shield(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, arm_swing * 0.35)
	var middle := Vector3(-0.44, 1.02, 0.31)
	var turn := Vector3(0.0, -16.0, 0.0)
	s.paint(Surface.METAL, trim)
	s.block(middle + Vector3(0.0, 0.14, 0.0), Vector3(0.44, 0.46, 0.055), turn, 1.12, 0.02)
	s.block(middle + Vector3(0.0, -0.27, 0.0), Vector3(0.08, 0.40, 0.055), turn, 5.4, 0.02)
	s.paint(Surface.METAL, blade)
	s.block(middle + Vector3(-0.006, 0.135, 0.022), Vector3(0.37, 0.39, 0.055), turn, 1.12, 0.02)
	s.block(middle + Vector3(-0.006, -0.25, 0.022), Vector3(0.07, 0.34, 0.055), turn, 5.2, 0.02)
	s.paint(Surface.BONE, BONE)
	s.melt(0.012)
	s.egg(middle + Vector3(-0.018, 0.150, 0.066), Vector3(0.100, 0.105, 0.060))
	s.egg(middle + Vector3(-0.022, 0.050, 0.070), Vector3(0.062, 0.060, 0.046))
	for side in SIDES:
		s.path([middle + Vector3(0.080 * side - 0.018, 0.200, 0.060), middle + Vector3(0.150 * side - 0.018, 0.250, 0.055), middle + Vector3(0.165 * side - 0.018, 0.330, 0.070)], [0.028, 0.022, 0.004])
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(middle + Vector3(0.040 * side - 0.024, 0.145, 0.120), Vector3(0.024, 0.020, 0.012))
	s.stop_moving()


func add_weapons(s: Sculpture) -> void:
	add_shield(s)
	_add_flamberge(s)


func _add_flamberge(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing)
	var way := Vector3(0.24, 0.90, 0.36).normalized()
	var across := Vector3(1.0, -0.20, 0.0).normalized()
	s.paint(Surface.LEATHER, GRIP)
	s.limb(HAND - way * 0.24, HAND + way * 0.12, 0.026, 0.026)
	s.paint(Surface.METAL, trim)
	s.egg(HAND - way * 0.26, Vector3.ONE * 0.044)
	s.path([HAND + way * 0.20 - across * 0.20, HAND + way * 0.12, HAND + way * 0.20 + across * 0.20], [0.012, 0.036, 0.012])
	var line: Array[Vector3] = []
	var wide: Array[float] = []
	for bend in 7:
		line.append(HAND + way * (0.14 + 0.185 * bend) + across * 0.034 * sin(bend * PI * 0.5))
		wide.append(0.074 - 0.004 * bend if bend < 6 else 0.004)
	s.paint(Surface.METAL, blade)
	s.melt(0.006)
	s.path(line, wide, 0.34, Vector3(0.0, -0.36, 0.90))
	s.melt(0.0)
	s.paint(Surface.FLAME, EMBER)
	for bend in 5:
		s.limb(line[bend] + Vector3(0.0, 0.0, 0.010), line[bend + 1] + Vector3(0.0, 0.0, 0.010), 0.028, 0.026, 0.95, Vector3(0.0, -0.36, 0.90))
	s.stop_moving()


func get_look() -> Dictionary:
	return {"brightness": 1.65, "rim_strength": 0.9, "rim_color": Color(0.94, 0.74, 0.58), "eye_glow": 1.9}
