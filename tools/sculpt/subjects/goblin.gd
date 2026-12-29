extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SKIN := Color(0.56, 0.64, 0.24)
const DARK_SKIN := Color(0.44, 0.50, 0.20)
const LEATHER := Color(0.36, 0.22, 0.12)
const FUR := Color(0.38, 0.30, 0.22)
const RAG := Color(0.42, 0.26, 0.13)
const EYE := Color(1.0, 0.78, 0.18)
const HOLLOW := Color(0.06, 0.03, 0.02)
const TOOTH := Color(0.80, 0.74, 0.56)
const STEEL := Color(0.60, 0.60, 0.60)

const HIP_HEIGHT := 0.46
const KNEE_HEIGHT := 0.27
const SHOULDER_HEIGHT := 0.74
const LEG_SWING := 0.75
const KNEE_BEND := 0.7
const ARM_SWING := 0.6


func build(s: Sculpture) -> void:
	s.cell = 0.0105
	s.triangles = 1050
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_torso(s)
	_add_head(s)
	for side in SIDES:
		_add_arm(s, side)
	_add_dagger(s)


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.melt(0.02)
	s.paint(Surface.SKIN, DARK_SKIN)
	s.limb(Vector3(0.075 * side, 0.45, -0.02), Vector3(0.15 * side, 0.28, 0.075), 0.062, 0.046)
	s.bend_from(KNEE_HEIGHT, KNEE_BEND * side)
	s.limb(Vector3(0.15 * side, 0.27, 0.07), Vector3(0.145 * side, 0.09, -0.02), 0.046, 0.032)
	s.paint(Surface.LEATHER, LEATHER)
	s.melt(0.0)
	s.limb(Vector3(0.145 * side, 0.15, 0.0), Vector3(0.145 * side, 0.06, -0.02), 0.043, 0.043)
	s.limb(Vector3(0.145 * side, 0.045, -0.03), Vector3(0.175 * side, 0.035, 0.14), 0.042, 0.032)
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, LEG_SWING * 0.7)
	s.paint(Surface.CLOTH, RAG, 1.6)
	s.skirt(Vector3(0.0, 0.29, 0.0), Vector3(0.0, 0.5, 0.0), 0.17, 0.115, 0.85, Vector2(7.0, 0.035))
	s.stop_moving()
	s.paint(Surface.SKIN, SKIN)
	s.melt(0.03)
	s.egg(Vector3(0.0, 0.55, 0.01), Vector3(0.125, 0.12, 0.115))
	s.paint(Surface.LEATHER, LEATHER)
	s.egg(Vector3(0.0, 0.66, -0.01), Vector3(0.155, 0.13, 0.12), Vector3(18.0, 0.0, 0.0))
	s.melt(0.0)
	s.hoop(Vector3(0.0, 0.49, 0.0), Vector2(0.128, 0.112), 0.022)
	s.limb(Vector3(-0.12, 0.76, 0.07), Vector3(0.10, 0.53, 0.115), 0.018, 0.018)
	s.paint(Surface.METAL, STEEL)
	s.block(Vector3(0.0, 0.49, 0.12), Vector3(0.06, 0.05, 0.025))
	s.paint(Surface.FUR, FUR)
	s.melt(0.02)
	for side in SIDES:
		s.egg(Vector3(0.12 * side, 0.775, -0.01), Vector3(0.095, 0.058, 0.095), Vector3(0.0, 0.0, -22.0 * side))
	s.egg(Vector3(0.0, 0.80, -0.055), Vector3(0.12, 0.065, 0.08))
	s.melt(0.0)


func _add_head(s: Sculpture) -> void:
	s.refine(1.5)
	s.paint(Surface.SKIN, SKIN)
	s.melt(0.028)
	s.egg(Vector3(0.0, 0.95, 0.085), Vector3(0.132, 0.122, 0.135))
	s.egg(Vector3(0.0, 0.875, 0.135), Vector3(0.09, 0.062, 0.095))
	s.limb(Vector3(0.0, 0.955, 0.2), Vector3(0.0, 0.90, 0.30), 0.032, 0.013)
	for side in SIDES:
		s.limb(Vector3(0.02 * side, 1.0, 0.205), Vector3(0.105 * side, 1.02, 0.15), 0.022, 0.016)
		s.limb(Vector3(0.11 * side, 0.95, 0.05), Vector3(0.235 * side, 1.02, 0.01), 0.05, 0.05, 0.42, Vector3(0.0, 0.2, 1.0))
		s.limb(Vector3(0.235 * side, 1.02, 0.01), Vector3(0.375 * side, 1.12, -0.06), 0.05, 0.011, 0.42, Vector3(0.0, 0.2, 1.0))
	s.melt(0.008)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.055 * side, 0.965, 0.215), Vector3(0.036, 0.024, 0.036), Vector3(0.0, 0.0, 14.0 * side))
		s.block(Vector3(0.0, 0.862, 0.22), Vector3(0.12, 0.02, 0.09))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.054 * side, 0.963, 0.198), Vector3(0.023, 0.016, 0.02))
	s.paint(Surface.BONE, TOOTH)
	for side in SIDES:
		s.limb(Vector3(0.042 * side, 0.85, 0.212), Vector3(0.045 * side, 0.893, 0.222), 0.0125, 0.007)
	s.refine(1.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	var elbow := Vector3(0.245 * side, 0.55, -0.045)
	var wrist := Vector3(0.24 * side, 0.45, 0.13)
	s.paint(Surface.SKIN, SKIN)
	s.melt(0.015)
	s.limb(Vector3(0.165 * side, 0.74, 0.0), elbow, 0.046, 0.036)
	s.limb(elbow, wrist, 0.040, 0.034)
	s.egg(wrist + Vector3(0.0, -0.005, 0.045), Vector3(0.042, 0.04, 0.052))
	s.melt(0.0)
	s.paint(Surface.LEATHER, LEATHER)
	s.limb(elbow.lerp(wrist, 0.45), elbow.lerp(wrist, 0.85), 0.047, 0.043)
	s.stop_moving()


func _add_dagger(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	var hand := Vector3(0.24, 0.445, 0.18)
	var way := Vector3(0.12, 0.6, 0.78).normalized()
	s.paint(Surface.LEATHER, LEATHER)
	s.limb(hand - way * 0.07, hand + way * 0.05, 0.018, 0.018)
	s.paint(Surface.METAL, STEEL)
	s.limb(hand + way * 0.055 - Vector3(0.05, 0.0, 0.0), hand + way * 0.055 + Vector3(0.05, 0.0, 0.0), 0.015, 0.015)
	s.blade(hand + way * 0.05, hand + way * 0.42, 0.085, 0.028, Vector3(0.0, -0.8, 0.6), 0.6)
	s.stop_moving()
