extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const HOLLOW := Color(0.02, 0.018, 0.022)
const GRIP := Color(0.17, 0.11, 0.08)
const HIP_HEIGHT := 0.90
const KNEE_HEIGHT := 0.48
const SHOULDER_HEIGHT := 1.42
const HAND := Vector3(0.40, 1.00, 0.24)

var steel := Color(0.34, 0.35, 0.40)
var trim := Color(0.20, 0.19, 0.22)
var cloth := Color(0.30, 0.05, 0.05)
var glow := Color(1.0, 0.20, 0.14)
var blade := Color(0.60, 0.62, 0.68)
var size := 1.25
var triangles := 1700
var leg_swing := 0.5
var arm_swing := 0.34


func build(s: Sculpture) -> void:
	s.cell = 0.0135 * size
	s.triangles = triangles
	s.scale_everything(size)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_torso(s)
	_add_tabard(s)
	add_head(s)
	for side in SIDES:
		_add_arm(s, side)
	add_weapons(s)


func add_head(s: Sculpture) -> void:
	add_great_helm(s)
	add_horns(s)


func add_weapons(s: Sculpture) -> void:
	add_shield(s)
	add_sword(s)


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, leg_swing * side)
	s.paint(Surface.MAIL, trim)
	s.limb(Vector3(0.12 * side, 0.92, 0.0), Vector3(0.17 * side, 0.52, 0.03), 0.110, 0.080)
	s.paint(Surface.METAL, steel)
	s.limb(Vector3(0.135 * side, 0.84, 0.035), Vector3(0.17 * side, 0.58, 0.055), 0.112, 0.092)
	s.bend_from(KNEE_HEIGHT, 0.65 * side)
	s.egg(Vector3(0.175 * side, 0.50, 0.065), Vector3(0.095, 0.085, 0.090))
	s.limb(Vector3(0.175 * side, 0.53, 0.12), Vector3(0.18 * side, 0.60, 0.19), 0.034, 0.006)
	s.limb(Vector3(0.175 * side, 0.43, 0.01), Vector3(0.18 * side, 0.14, -0.01), 0.095, 0.075)
	s.paint(Surface.METAL, trim)
	s.hoop(Vector3(0.175 * side, 0.40, 0.01), Vector2(0.098, 0.098), 0.016)
	s.paint(Surface.METAL, steel)
	s.melt(0.012)
	s.limb(Vector3(0.18 * side, 0.080, -0.05), Vector3(0.20 * side, 0.058, 0.13), 0.082, 0.062)
	s.limb(Vector3(0.20 * side, 0.058, 0.13), Vector3(0.21 * side, 0.030, 0.26), 0.060, 0.014)
	s.melt(0.0)
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.paint(Surface.MAIL, trim)
	s.egg(Vector3(0.0, 0.98, 0.0), Vector3(0.200, 0.140, 0.155))
	s.paint(Surface.METAL, steel)
	s.melt(0.025)
	s.egg(Vector3(0.0, 1.27, 0.0), Vector3(0.265, 0.215, 0.190))
	s.limb(Vector3(0.0, 1.08, 0.145), Vector3(0.0, 1.40, 0.155), 0.045, 0.030)
	s.melt(0.0)
	s.paint(Surface.METAL, trim)
	s.hoop(Vector3(0.0, 1.085, 0.0), Vector2(0.215, 0.170), 0.022)
	s.hoop(Vector3(0.0, 1.45, 0.02), Vector2(0.160, 0.150), 0.036, Vector3(12.0, 0.0, 0.0))
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.block(Vector3(0.105 * side, 1.27, 0.19), Vector3(0.018, 0.15, 0.10), Vector3(0.0, 0.0, 28.0 * side))
	)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.block(Vector3(0.105 * side, 1.27, 0.128), Vector3(0.010, 0.13, 0.022), Vector3(0.0, 0.0, 28.0 * side))


func _add_tabard(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, leg_swing * 0.7)
	s.paint(Surface.CLOTH, cloth, 1.8)
	s.skirt(Vector3(0.0, 0.50, 0.0), Vector3(0.0, 1.02, 0.0), 0.285, 0.190, 0.85, Vector2(8.0, 0.045))
	s.skirt(Vector3(0.0, 0.24, -0.29), Vector3(0.0, 1.44, -0.13), 0.36, 0.24, 0.30, Vector2(8.0, 0.05))
	s.stop_moving()


func add_great_helm(s: Sculpture) -> void:
	s.refine(1.3)
	s.paint(Surface.METAL, steel)
	s.melt(0.014)
	s.limb(Vector3(0.0, 1.60, 0.035), Vector3(0.0, 1.74, 0.025), 0.130, 0.140, 1.08)
	s.egg(Vector3(0.0, 1.61, 0.115), Vector3(0.098, 0.140, 0.085))
	s.limb(Vector3(0.0, 1.92, -0.06), Vector3(0.0, 1.70, 0.185), 0.018, 0.018)
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.block(Vector3(0.070 * side, 1.705, 0.170), Vector3(0.105, 0.036, 0.15), Vector3(0.0, 24.0 * side, 13.0 * side))
		for slit in 3:
			s.block(Vector3(0.034 * (slit - 1), 1.565, 0.195), Vector3(0.012, 0.085, 0.06))
	)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.062 * side, 1.702, 0.118), Vector3(0.030, 0.012, 0.016), Vector3(0.0, 0.0, 13.0 * side))
	s.refine(1.0)


func add_horns(s: Sculpture) -> void:
	s.paint(Surface.METAL, trim)
	s.melt(0.008)
	for side in SIDES:
		s.path(
			[Vector3(0.12 * side, 1.79, 0.02), Vector3(0.21 * side, 1.86, -0.02), Vector3(0.25 * side, 1.98, -0.06), Vector3(0.23 * side, 2.12, -0.07)],
			[0.040, 0.034, 0.024, 0.006]
		)
	s.melt(0.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing * side)
	var shoulder := Vector3(0.33 * side, 1.44, 0.0)
	var elbow := Vector3(0.395 * side, 1.14, -0.04)
	var wrist := Vector3(0.40 * side, 1.02, 0.16)
	s.paint(Surface.MAIL, trim)
	s.limb(shoulder, elbow, 0.085, 0.070)
	s.paint(Surface.METAL, steel)
	s.egg(elbow, Vector3(0.086, 0.082, 0.086))
	s.limb(elbow, wrist, 0.076, 0.066)
	s.egg(Vector3(HAND.x * side, HAND.y, HAND.z), Vector3(0.062, 0.058, 0.066))
	s.melt(0.012)
	s.egg(shoulder + Vector3(0.0, 0.035, 0.0), Vector3(0.165, 0.112, 0.160), Vector3(0.0, 0.0, -20.0 * side))
	s.melt(0.0)
	s.egg(shoulder + Vector3(0.050 * side, -0.050, 0.0), Vector3(0.135, 0.080, 0.145), Vector3(0.0, 0.0, -34.0 * side))
	s.paint(Surface.METAL, trim)
	s.hoop(shoulder + Vector3(0.012 * side, 0.004, 0.0), Vector2(0.160, 0.156), 0.013, Vector3(0.0, 0.0, -22.0 * side))
	s.limb(shoulder + Vector3(0.05 * side, 0.11, 0.0), shoulder + Vector3(0.13 * side, 0.29, 0.0), 0.034, 0.006)
	s.stop_moving()


func add_shield(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, arm_swing * 0.35)
	var middle := Vector3(-0.44, 1.02, 0.31)
	var turn := Vector3(0.0, -16.0, 0.0)
	s.paint(Surface.METAL, trim)
	s.block(middle + Vector3(0.0, 0.10, 0.0), Vector3(0.42, 0.40, 0.055), turn, 1.0, 0.02)
	s.block(middle + Vector3(0.0, -0.25, 0.0), Vector3(0.10, 0.34, 0.055), turn, 4.2, 0.02)
	s.paint(Surface.METAL, steel)
	s.block(middle + Vector3(-0.006, 0.095, 0.020), Vector3(0.36, 0.35, 0.055), turn, 1.0, 0.02)
	s.block(middle + Vector3(-0.006, -0.22, 0.020), Vector3(0.09, 0.30, 0.055), turn, 4.0, 0.02)
	s.paint(Surface.GLOW, glow)
	s.block(middle + Vector3(-0.014, 0.0, 0.050), Vector3(0.018, 0.34, 0.012), turn)
	s.block(middle + Vector3(-0.014, 0.08, 0.050), Vector3(0.18, 0.018, 0.012), turn)
	s.stop_moving()


func add_sword(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing)
	var way := Vector3(0.18, 0.84, 0.42).normalized()
	s.paint(Surface.LEATHER, GRIP)
	s.limb(HAND - way * 0.16, HAND + way * 0.10, 0.024, 0.024)
	s.paint(Surface.METAL, trim)
	s.egg(HAND - way * 0.18, Vector3.ONE * 0.036)
	s.path(
		[HAND + way * 0.15 - Vector3(0.17, 0.0, 0.0), HAND + way * 0.11, HAND + way * 0.15 + Vector3(0.17, 0.0, 0.0)],
		[0.012, 0.030, 0.012]
	)
	s.paint(Surface.METAL, blade)
	s.blade(HAND + way * 0.10, HAND + way * 1.05, 0.125, 0.042, Vector3(0.0, -0.45, 0.84), 0.3)
	s.paint(Surface.GLOW, glow)
	s.limb(HAND + way * 0.16, HAND + way * 0.70, 0.013, 0.006)
	s.stop_moving()
