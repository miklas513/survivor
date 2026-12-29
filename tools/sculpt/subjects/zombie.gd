extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SKIN := Color(0.56, 0.62, 0.50)
const DARK_SKIN := Color(0.42, 0.47, 0.38)
const SHIRT := Color(0.29, 0.33, 0.38)
const TROUSERS := Color(0.24, 0.18, 0.14)
const WOUND := Color(0.42, 0.06, 0.05)
const BONE := Color(0.82, 0.76, 0.60)
const HAIR := Color(0.16, 0.13, 0.11)
const EYE := Color(0.86, 0.34, 0.14)
const HOLLOW := Color(0.05, 0.02, 0.02)

const HIP_HEIGHT := 0.94
const KNEE_HEIGHT := 0.5
const SHOULDER_HEIGHT := 1.5
const LEG_SWING := 0.45
const KNEE_BEND := 0.45
const ARM_SWING := 0.14


func build(s: Sculpture) -> void:
	s.cell = 0.0145
	s.triangles = 1110
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_torso(s)
	_add_head(s)
	for side in SIDES:
		_add_arm(s, side)


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.melt(0.03)
	s.paint(Surface.CLOTH, TROUSERS, 1.7)
	s.limb(Vector3(0.12 * side, 0.94, 0.0), Vector3(0.17 * side, 0.52, 0.04), 0.125, 0.092)
	s.bend_from(KNEE_HEIGHT, KNEE_BEND * side)
	var is_torn := side > 0.0
	s.limb(Vector3(0.17 * side, 0.5, 0.03), Vector3(0.18 * side, 0.36 if is_torn else 0.17, 0.0), 0.09, 0.088)
	s.paint(Surface.SKIN, DARK_SKIN, 0.5)
	s.melt(0.0)
	s.limb(Vector3(0.18 * side, 0.38, 0.0), Vector3(0.185 * side, 0.09, -0.01), 0.064, 0.05)
	s.melt(0.02)
	s.limb(Vector3(0.185 * side, 0.06, -0.05), Vector3(0.22 * side, 0.045, 0.17), 0.06, 0.045)
	s.melt(0.0)
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, LEG_SWING * 0.6)
	s.paint(Surface.CLOTH, SHIRT, 1.7)
	s.skirt(Vector3(0.0, 0.78, 0.0), Vector3(0.0, 1.06, 0.01), 0.245, 0.205, 0.8, Vector2(8.0, 0.045))
	s.stop_moving()
	s.melt(0.05)
	s.egg(Vector3(0.0, 1.13, 0.03), Vector3(0.225, 0.22, 0.19))
	s.egg(Vector3(0.0, 1.38, 0.0), Vector3(0.275, 0.21, 0.19), Vector3(20.0, 0.0, 0.0))
	s.melt(0.012)
	s.paint(Surface.SKIN, WOUND)
	s.carve(func() -> void:
		s.egg(Vector3(0.10, 1.24, 0.225), Vector3(0.115, 0.135, 0.075), Vector3(0.0, 0.0, -14.0))
	)
	s.melt(0.0)
	s.paint(Surface.BONE, BONE)
	for rib in 3:
		s.limb(Vector3(0.01, 1.165 + 0.062 * rib, 0.20), Vector3(0.195, 1.19 + 0.062 * rib, 0.15), 0.0185, 0.0165)
	s.paint(Surface.LEATHER, TROUSERS.lightened(0.05))
	s.hoop(Vector3(0.0, 0.98, 0.01), Vector2(0.215, 0.18), 0.024)
	s.paint(Surface.CLOTH, SHIRT.darkened(0.2), 1.7)
	s.hoop(Vector3(0.01, 1.53, 0.05), Vector2(0.125, 0.12), 0.034, Vector3(24.0, 0.0, 6.0))


func _add_head(s: Sculpture) -> void:
	s.refine(1.4)
	s.place(Transform3D(Basis.from_euler(Vector3(0.12, 0.0, -0.20)), Vector3(0.02, 1.55, 0.09)))
	s.paint(Surface.SKIN, SKIN, 0.5)
	s.melt(0.03)
	s.limb(Vector3(0.0, -0.08, -0.03), Vector3(0.0, 0.08, 0.0), 0.075, 0.07)
	s.egg(Vector3(0.0, 0.185, 0.025), Vector3(0.118, 0.135, 0.13))
	s.block(Vector3(0.0, 0.07, 0.085), Vector3(0.13, 0.07, 0.11), Vector3(14.0, 0.0, 0.0), 1.1, 0.03)
	s.limb(Vector3(0.0, 0.18, 0.145), Vector3(0.0, 0.14, 0.165), 0.015, 0.019)
	for side in SIDES:
		s.limb(Vector3(0.014 * side, 0.222, 0.148), Vector3(0.088 * side, 0.232, 0.105), 0.019, 0.013)
		s.egg(Vector3(0.118 * side, 0.16, 0.01), Vector3(0.016, 0.036, 0.028))
	s.melt(0.012)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.047 * side, 0.195, 0.15), Vector3(0.030, 0.021, 0.045))
		s.egg(Vector3(0.0, 0.098, 0.155), Vector3(0.052, 0.022, 0.04))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.046 * side, 0.192, 0.116), Vector3(0.0105, 0.009, 0.010))
	s.paint(Surface.FUR, HAIR)
	s.melt(0.02)
	s.egg(Vector3(-0.03, 0.27, -0.03), Vector3(0.095, 0.058, 0.105), Vector3(-18.0, 0.0, 12.0))
	s.limb(Vector3(-0.07, 0.25, -0.05), Vector3(-0.115, 0.09, -0.04), 0.04, 0.018)
	s.limb(Vector3(0.0, 0.25, -0.09), Vector3(0.01, 0.06, -0.12), 0.055, 0.025)
	s.melt(0.0)
	s.reset_place()
	s.refine(1.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, ARM_SWING * side)
	var shoulder := Vector3(0.29 * side, 1.46, 0.02)
	var elbow := Vector3(0.36 * side, 1.27 + 0.05 * side, 0.27)
	var wrist := Vector3(0.30 * side, 1.31 + 0.07 * side, 0.53)
	s.paint(Surface.CLOTH, SHIRT, 1.7)
	s.melt(0.03)
	s.limb(shoulder, elbow, 0.105, 0.085)
	s.paint(Surface.SKIN, SKIN, 0.5)
	s.melt(0.0)
	s.limb(elbow, wrist, 0.062, 0.045)
	s.melt(0.015)
	s.egg(wrist + Vector3(0.0, -0.01, 0.055), Vector3(0.052, 0.034, 0.06))
	for finger in 4:
		var knuckle := wrist + Vector3(0.027 * (finger - 1.5), -0.005, 0.095)
		s.limb(knuckle, knuckle + Vector3(0.010 * (finger - 1.5), -0.035, 0.075), 0.0165, 0.0125)
	s.melt(0.0)
	s.stop_moving()
