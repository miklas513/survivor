extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const STEEL := Color(0.60, 0.63, 0.68)
const DARK_STEEL := Color(0.36, 0.38, 0.43)
const BRASS := Color(0.70, 0.50, 0.22)
const CLOTH := Color(0.52, 0.08, 0.07)
const PLUME := Color(0.74, 0.09, 0.07)
const LEATHER := Color(0.30, 0.19, 0.11)
const VISOR := Color(0.02, 0.02, 0.025)

const HIP_HEIGHT := 0.92
const KNEE_HEIGHT := 0.5
const SHOULDER_HEIGHT := 1.43
const LEG_SWING := 0.6
const KNEE_BEND := 0.75
const ARM_SWING := 0.32


func build(s: Sculpture) -> void:
	s.cell = 0.0135
	s.triangles = 1800
	s.headwear_triangles = 520
	s.texture_size = 512
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_torso(s)
	_add_cape(s)
	_add_coif(s)
	s.group = Sculpture.HEADWEAR
	_add_helm(s)
	s.group = 0
	for side in SIDES:
		_add_arm(s, side)
	_add_sword(s)
	_add_shield(s)


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.paint(Surface.METAL, DARK_STEEL)
	s.limb(Vector3(0.10 * side, 0.92, 0.0), Vector3(0.13 * side, 0.54, 0.02), 0.095, 0.072)
	s.bend_from(KNEE_HEIGHT, KNEE_BEND * side)
	s.paint(Surface.METAL, STEEL)
	s.limb(Vector3(0.13 * side, 0.45, 0.0), Vector3(0.14 * side, 0.13, -0.015), 0.074, 0.052)
	s.egg(Vector3(0.13 * side, 0.51, 0.045), Vector3(0.066, 0.075, 0.066))
	s.paint(Surface.METAL, BRASS)
	s.hoop(Vector3(0.13 * side, 0.44, 0.0), Vector2(0.074, 0.076), 0.012)
	s.paint(Surface.METAL, DARK_STEEL)
	s.limb(Vector3(0.14 * side, 0.065, -0.05), Vector3(0.165 * side, 0.05, 0.17), 0.062, 0.042)
	s.block(Vector3(0.15 * side, 0.02, 0.05), Vector3(0.11, 0.04, 0.28), Vector3(0.0, 6.0 * side, 0.0))
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, LEG_SWING * 0.9)
	s.paint(Surface.CLOTH, CLOTH)
	s.skirt(Vector3(0.0, 0.56, 0.0), Vector3(0.0, 1.0, 0.0), 0.255, 0.165, 0.82, Vector2(8.0, 0.032))
	s.stop_moving()
	s.melt(0.03)
	s.egg(Vector3(0.0, 1.21, 0.0), Vector3(0.205, 0.27, 0.15))
	s.egg(Vector3(0.0, 1.31, 0.05), Vector3(0.17, 0.14, 0.13))
	s.melt(0.0)
	s.paint(Surface.LEATHER, LEATHER)
	s.hoop(Vector3(0.0, 1.0, 0.0), Vector2(0.178, 0.148), 0.024)
	s.block(Vector3(0.15, 0.93, 0.1), Vector3(0.09, 0.1, 0.06), Vector3(0.0, 45.0, 0.0))
	s.paint(Surface.METAL, BRASS)
	s.block(Vector3(0.0, 1.0, 0.155), Vector3(0.075, 0.07, 0.03))
	s.paint(Surface.METAL, STEEL)
	s.skirt(Vector3(0.0, 1.38, 0.0), Vector3(0.0, 1.54, 0.01), 0.17, 0.092, 0.92, Vector2.ZERO)
	s.paint(Surface.METAL, BRASS)
	s.hoop(Vector3(0.0, 1.39, 0.0), Vector2(0.168, 0.155), 0.013)


func _add_cape(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.2)
	s.paint(Surface.CLOTH, CLOTH.darkened(0.18))
	s.skirt(Vector3(0.0, 0.36, -0.27), Vector3(0.0, 1.45, -0.09), 0.34, 0.2, 0.36, Vector2(9.0, 0.045))
	s.stop_moving()


func _add_coif(s: Sculpture) -> void:
	s.paint(Surface.MAIL, DARK_STEEL)
	s.melt(0.03)
	s.egg(Vector3(0.0, 1.62, 0.0), Vector3(0.085, 0.11, 0.09))
	s.limb(Vector3(0.0, 1.44, 0.0), Vector3(0.0, 1.55, 0.0), 0.10, 0.08)
	s.melt(0.0)


static func add_great_helm(s: Sculpture, steel: Color) -> void:
	s.paint(Surface.METAL, steel)
	s.melt(0.018)
	s.limb(Vector3(0.0, 1.60, 0.012), Vector3(0.0, 1.725, 0.0), 0.122, 0.138, 1.08)
	s.egg(Vector3(0.0, 1.605, 0.085), Vector3(0.096, 0.128, 0.090))
	s.limb(Vector3(0.0, 1.52, 0.165), Vector3(0.0, 1.72, 0.155), 0.012, 0.016)
	s.melt(0.0)
	s.paint(Surface.VOID, VISOR)
	s.carve(func() -> void:
		s.block(Vector3(0.0, 1.43, 0.0), Vector3(0.5, 0.12, 0.5))
		for side in SIDES:
			s.block(Vector3(0.064 * side, 1.695, 0.150), Vector3(0.092, 0.024, 0.12), Vector3(0.0, 24.0 * side, 3.0 * side))
	)
	for side in SIDES:
		for row in 3:
			for hole in 2:
				s.block(Vector3((0.036 + 0.030 * hole) * side, 1.628 - 0.036 * row, 0.166 - 0.014 * hole - 0.006 * row), Vector3(0.016, 0.018, 0.02), Vector3(0.0, 24.0 * side, 0.0))


static func add_plume(s: Sculpture) -> void:
	s.paint(Surface.FUR, PLUME)
	s.melt(0.02)
	s.path(
		[Vector3(0.0, 1.85, 0.03), Vector3(0.0, 2.00, 0.03), Vector3(0.0, 2.07, -0.07), Vector3(0.0, 2.00, -0.20), Vector3(0.0, 1.82, -0.27), Vector3(0.0, 1.64, -0.27)],
		[0.024, 0.052, 0.068, 0.066, 0.050, 0.014]
	)
	s.melt(0.0)


func _add_helm(s: Sculpture) -> void:
	s.refine(1.3)
	add_great_helm(s, STEEL)
	s.paint(Surface.METAL, BRASS)
	s.hoop(Vector3(0.0, 1.735, 0.0), Vector2(0.139, 0.150), 0.014)
	s.limb(Vector3(0.0, 1.51, 0.176), Vector3(0.0, 1.73, 0.160), 0.012, 0.015)
	s.hoop(Vector3(0.0, 1.50, 0.022), Vector2(0.112, 0.130), 0.015)
	s.limb(Vector3(0.0, 1.86, -0.02), Vector3(0.0, 1.745, 0.145), 0.013, 0.013)
	add_plume(s)
	s.refine(1.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	var elbow := Vector3(0.325 * side, 1.12, -0.05)
	var wrist := Vector3(0.335 * side, 1.02, 0.17)
	s.paint(Surface.MAIL, DARK_STEEL)
	s.limb(Vector3(0.26 * side, 1.38, 0.0), elbow, 0.066, 0.056)
	s.paint(Surface.METAL, STEEL)
	s.limb(elbow, wrist, 0.056, 0.044)
	s.egg(elbow, Vector3(0.065, 0.062, 0.065))
	s.egg(Vector3(0.275 * side, 1.335, 0.0), Vector3(0.092, 0.075, 0.1), Vector3(0.0, 0.0, -24.0 * side))
	s.egg(Vector3(0.25 * side, 1.42, 0.0), Vector3(0.115, 0.095, 0.128), Vector3(0.0, 0.0, -24.0 * side))
	s.paint(Surface.METAL, BRASS)
	s.hoop(Vector3(0.262 * side, 1.392, 0.0), Vector2(0.108, 0.124), 0.012, Vector3(0.0, 0.0, -24.0 * side))
	s.hoop(Vector3(0.332 * side, 1.045, 0.115), Vector2(0.052, 0.052), 0.012, Vector3(66.0, 0.0, 0.0))
	s.paint(Surface.METAL, DARK_STEEL)
	s.egg(Vector3(0.337 * side, 1.01, 0.215), Vector3(0.05, 0.052, 0.058))
	s.stop_moving()


func _add_sword(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	var hand := Vector3(0.337, 1.01, 0.225)
	var way := Vector3(0.16, 0.82, 0.42).normalized()
	s.paint(Surface.LEATHER, LEATHER)
	s.limb(hand - way * 0.11, hand + way * 0.09, 0.02, 0.022)
	s.paint(Surface.METAL, BRASS)
	s.egg(hand - way * 0.13, Vector3.ONE * 0.034)
	var across := Vector3(0.95, -0.18, 0.0).normalized()
	s.limb(hand + way * 0.1 - across * 0.12, hand + way * 0.1 + across * 0.12, 0.02, 0.02)
	s.paint(Surface.METAL, Color(0.82, 0.85, 0.9))
	s.blade(hand + way * 0.1, hand + way * 0.92, 0.088, 0.034, Vector3(0.0, -0.45, 0.9), 0.28)
	s.stop_moving()


func _add_shield(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, ARM_SWING * 0.5)
	s.place(Transform3D(Basis.from_euler(Vector3(-0.12, -0.42, 0.06)), Vector3(-0.41, 1.03, 0.25)))
	s.paint(Surface.METAL, STEEL)
	s.block(Vector3(0.0, 0.0, 0.0), Vector3(0.25, 0.6, 0.032), Vector3.ZERO, 1.72, 0.012)
	s.paint(Surface.LEATHER, CLOTH.lightened(0.04))
	s.block(Vector3(0.0, 0.004, 0.014), Vector3(0.21, 0.53, 0.034), Vector3.ZERO, 1.76, 0.012)
	s.paint(Surface.METAL, BRASS)
	s.block(Vector3(0.0, 0.02, 0.026), Vector3(0.034, 0.44, 0.024))
	s.block(Vector3(0.0, 0.1, 0.026), Vector3(0.26, 0.034, 0.024))
	s.egg(Vector3(0.0, 0.1, 0.03), Vector3(0.058, 0.058, 0.045))
	s.reset_place()
	s.stop_moving()
