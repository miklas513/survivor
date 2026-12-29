extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const ROBE := Color(0.40, 0.21, 0.62)
const DARK_ROBE := Color(0.25, 0.13, 0.42)
const BRASS := Color(0.72, 0.52, 0.24)
const SKIN := Color(0.70, 0.50, 0.38)
const BEARD := Color(0.80, 0.77, 0.70)
const LEATHER := Color(0.30, 0.19, 0.11)
const WOOD := Color(0.36, 0.25, 0.16)
const ARCANE := Color(0.35, 0.88, 0.96)
const HOLLOW := Color(0.03, 0.02, 0.03)

const HIP_HEIGHT := 0.9
const KNEE_HEIGHT := 0.48
const SHOULDER_HEIGHT := 1.4
const LEG_SWING := 0.5
const ARM_SWING := 0.3


func build(s: Sculpture) -> void:
	s.cell = 0.0135
	s.triangles = 1750
	s.texture_size = 512
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_robe(s)
	_add_head(s)
	_add_hat(s)
	for side in SIDES:
		_add_arm(s, side)
	_add_staff(s)


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.paint(Surface.LEATHER, LEATHER)
	s.limb(Vector3(0.12 * side, 0.4, 0.0), Vector3(0.12 * side, 0.1, -0.01), 0.07, 0.055)
	s.limb(Vector3(0.12 * side, 0.06, -0.03), Vector3(0.145 * side, 0.045, 0.2), 0.06, 0.04)
	s.stop_moving()


func _add_robe(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, LEG_SWING * 0.85)
	s.paint(Surface.CLOTH, ROBE)
	s.skirt(Vector3(0.0, 0.1, -0.02), Vector3(0.0, 1.0, 0.0), 0.33, 0.155, 0.88, Vector2(9.0, 0.045))
	s.paint(Surface.CLOTH, DARK_ROBE)
	s.block(Vector3(0.0, 0.60, 0.20), Vector3(0.17, 0.78, 0.045), Vector3(-10.0, 0.0, 0.0), 0.7)
	s.paint(Surface.METAL, BRASS)
	for side in SIDES:
		s.limb(Vector3(0.078 * side, 0.24, 0.29), Vector3(0.055 * side, 0.96, 0.165), 0.013, 0.012)
	s.stop_moving()
	s.paint(Surface.CLOTH, ROBE)
	s.melt(0.04)
	s.egg(Vector3(0.0, 1.2, 0.0), Vector3(0.185, 0.27, 0.14))
	s.melt(0.0)
	s.paint(Surface.LEATHER, LEATHER)
	s.hoop(Vector3(0.0, 0.99, 0.0), Vector2(0.168, 0.145), 0.026)
	s.block(Vector3(-0.17, 0.89, 0.09), Vector3(0.1, 0.12, 0.07), Vector3(0.0, -50.0, 0.0), 0.85)
	s.limb(Vector3(0.18, 0.93, 0.06), Vector3(0.19, 0.8, 0.07), 0.03, 0.036)
	s.paint(Surface.METAL, BRASS)
	s.block(Vector3(0.0, 0.99, 0.15), Vector3(0.08, 0.07, 0.03))
	s.paint(Surface.CLOTH, DARK_ROBE)
	s.skirt(Vector3(0.0, 1.16, -0.02), Vector3(0.0, 1.50, 0.0), 0.29, 0.11, 0.78, Vector2(7.0, 0.03))
	s.skirt(Vector3(0.0, 0.3, -0.23), Vector3(0.0, 1.45, -0.07), 0.33, 0.19, 0.36, Vector2(8.0, 0.045))
	s.paint(Surface.METAL, BRASS)
	s.hoop(Vector3(0.0, 1.45, 0.0), Vector2(0.155, 0.13), 0.016, Vector3(8.0, 0.0, 0.0))


func _add_head(s: Sculpture) -> void:
	s.refine(1.5)
	s.paint(Surface.SKIN, SKIN)
	s.melt(0.02)
	s.egg(Vector3(0.0, 1.63, 0.02), Vector3(0.088, 0.125, 0.105))
	s.limb(Vector3(0.0, 1.655, 0.115), Vector3(0.0, 1.605, 0.15), 0.017, 0.024)
	s.paint(Surface.VOID, Color(0.16, 0.08, 0.06))
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.036 * side, 1.655, 0.118), Vector3(0.022, 0.014, 0.022))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, ARCANE.darkened(0.25))
	for side in SIDES:
		s.egg(Vector3(0.036 * side, 1.655, 0.105), Vector3(0.011, 0.010, 0.012))
	s.paint(Surface.FUR, BEARD)
	s.melt(0.015)
	s.path([Vector3(0.0, 1.66, -0.04), Vector3(0.0, 1.54, -0.085), Vector3(0.0, 1.38, -0.13)], [0.100, 0.098, 0.050], 0.7)
	s.path(
		[Vector3(0.0, 1.565, 0.075), Vector3(0.0, 1.47, 0.135), Vector3(0.0, 1.33, 0.175), Vector3(0.015, 1.15, 0.185)],
		[0.085, 0.082, 0.056, 0.012], 0.62
	)
	for side in SIDES:
		s.limb(Vector3(0.012 * side, 1.59, 0.135), Vector3(0.075 * side, 1.52, 0.115), 0.021, 0.01)
		s.limb(Vector3(0.085 * side, 1.67, -0.01), Vector3(0.10 * side, 1.46, 0.02), 0.036, 0.03)
		s.limb(Vector3(0.014 * side, 1.69, 0.125), Vector3(0.062 * side, 1.695, 0.105), 0.012, 0.009)
	s.melt(0.0)


func _add_hat(s: Sculpture) -> void:
	s.paint(Surface.CLOTH, ROBE)
	s.melt(0.03)
	s.skirt(Vector3(0.0, 1.70, 0.01), Vector3(0.0, 1.765, 0.0), 0.285, 0.13, 1.0, Vector2(3.0, 0.02))
	s.path(
		[Vector3(0.0, 1.77, 0.0), Vector3(0.0, 1.90, -0.02), Vector3(0.012, 2.02, -0.075), Vector3(0.02, 2.09, -0.17), Vector3(0.03, 2.05, -0.27)],
		[0.125, 0.096, 0.066, 0.04, 0.012]
	)
	s.melt(0.0)
	s.paint(Surface.LEATHER, LEATHER.lightened(0.05))
	s.hoop(Vector3(0.0, 1.79, 0.0), Vector2(0.122, 0.122), 0.021)
	s.paint(Surface.METAL, BRASS)
	s.egg(Vector3(0.0, 1.80, 0.13), Vector3(0.04, 0.046, 0.022))
	s.paint(Surface.GLOW, ARCANE)
	s.egg(Vector3(0.0, 1.80, 0.145), Vector3(0.022, 0.027, 0.02))
	s.refine(1.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side * (1.0 if side < 0.0 else 0.35))
	var elbow := Vector3(0.29 * side, 1.13, -0.03)
	var wrist := Vector3(0.31 * side, 1.05, 0.17)
	s.paint(Surface.CLOTH, ROBE)
	s.melt(0.02)
	s.limb(Vector3(0.2 * side, 1.4, 0.0), elbow, 0.07, 0.068)
	s.limb(elbow, wrist, 0.066, 0.088)
	s.limb(Vector3(0.305 * side, 1.08, 0.1), Vector3(0.315 * side, 0.92, 0.12), 0.07, 0.03)
	s.melt(0.0)
	s.paint(Surface.METAL, BRASS)
	s.hoop(wrist, Vector2(0.082, 0.082), 0.013, Vector3(68.0, 0.0, 0.0))
	s.paint(Surface.VOID, HOLLOW)
	s.egg(wrist + Vector3(0.0, 0.0, 0.012), Vector3(0.076, 0.076, 0.076))
	s.paint(Surface.SKIN, SKIN)
	s.limb(wrist, wrist + Vector3(0.012 * side, -0.01, 0.1), 0.03, 0.043)
	s.stop_moving()


func _add_staff(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * 0.35)
	s.paint(Surface.BARK, WOOD, 0.6)
	s.melt(0.012)
	s.path(
		[Vector3(0.34, 0.04, 0.26), Vector3(0.315, 0.5, 0.27), Vector3(0.33, 1.0, 0.275), Vector3(0.31, 1.45, 0.28), Vector3(0.33, 1.74, 0.29)],
		[0.02, 0.025, 0.024, 0.028, 0.036]
	)
	s.path(
		[Vector3(0.33, 1.72, 0.29), Vector3(0.25, 1.83, 0.29), Vector3(0.255, 1.97, 0.29), Vector3(0.31, 2.08, 0.29)],
		[0.032, 0.026, 0.021, 0.012]
	)
	s.path(
		[Vector3(0.33, 1.72, 0.29), Vector3(0.41, 1.82, 0.29), Vector3(0.42, 1.95, 0.29), Vector3(0.375, 2.03, 0.29)],
		[0.032, 0.026, 0.02, 0.012]
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, ARCANE)
	s.egg(Vector3(0.335, 1.90, 0.29), Vector3(0.045, 0.095, 0.045))
	s.stop_moving()
