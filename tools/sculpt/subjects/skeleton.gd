extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
var bone := Color(0.76, 0.69, 0.54)
var hollow := Color(0.035, 0.025, 0.02)
var rag := Color(0.33, 0.12, 0.09)
var rust := Color(0.52, 0.47, 0.42)
var grip := Color(0.25, 0.16, 0.1)
var eye := Color(0.30, 0.66, 0.78)

const HIP_HEIGHT := 0.84
const KNEE_HEIGHT := 0.45
const SHOULDER_HEIGHT := 1.27
const LEG_SWING := 0.6
const KNEE_BEND := 0.8
var arm_swing := 0.45
var size := 1.0
var triangles := 1500
const RIB_COUNT := 4


func build(s: Sculpture) -> void:
	s.cell = 0.0125
	s.triangles = triangles
	s.scale_everything(size)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_torso(s)
	_add_skull(s)
	for side in SIDES:
		_add_arm(s, side)
	_add_equipment(s)


func _add_equipment(s: Sculpture) -> void:
	_add_sword(s)


func _add_leg(s: Sculpture, side: float) -> void:
	s.paint(Surface.BONE, bone)
	s.melt(0.015)
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.limb(Vector3(0.09 * side, 0.83, 0.0), Vector3(0.13 * side, 0.48, 0.03), 0.040, 0.032)
	s.bend_from(KNEE_HEIGHT, KNEE_BEND * side)
	s.egg(Vector3(0.13 * side, 0.455, 0.035), Vector3(0.05, 0.048, 0.05))
	s.limb(Vector3(0.13 * side, 0.43, 0.02), Vector3(0.135 * side, 0.1, -0.02), 0.036, 0.027)
	s.limb(Vector3(0.135 * side, 0.05, -0.05), Vector3(0.16 * side, 0.035, 0.15), 0.038, 0.034)
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, LEG_SWING * 0.8)
	s.paint(Surface.CLOTH, rag, 1.6)
	s.melt(0.0)
	s.skirt(Vector3(0.0, 0.5, 0.0), Vector3(0.0, 0.88, 0.0), 0.185, 0.13, 0.78, Vector2(7.0, 0.05))
	s.stop_moving()
	s.paint(Surface.BONE, bone)
	s.melt(0.02)
	s.egg(Vector3(0.0, 0.875, -0.01), Vector3(0.145, 0.06, 0.09))
	s.limb(Vector3(0.0, 0.88, -0.03), Vector3(0.0, 1.08, -0.045), 0.036, 0.036)
	s.melt(0.0)
	s.paint(Surface.VOID, hollow)
	s.egg(Vector3(0.0, 1.17, 0.0), Vector3(0.12, 0.17, 0.09))
	s.paint(Surface.BONE, bone)
	for rib in RIB_COUNT:
		var width := 0.118 + 0.014 * rib
		s.hoop(Vector3(0.0, 1.035 + 0.072 * rib, 0.012), Vector2(width, width * 0.80), 0.0185, Vector3(14.0, 0.0, 0.0))
	s.limb(Vector3(0.0, 1.04, 0.115), Vector3(0.0, 1.27, 0.115), 0.022, 0.028)
	for side in SIDES:
		s.limb(Vector3(0.0, 1.30, 0.09), Vector3(0.2 * side, 1.31, 0.0), 0.024, 0.024)
		s.egg(Vector3(0.09 * side, 1.23, -0.1), Vector3(0.062, 0.08, 0.026))
	s.paint(Surface.CLOTH, rag.darkened(0.1), 1.6)
	s.skirt(Vector3(0.0, 1.27, -0.005), Vector3(0.0, 1.40, 0.02), 0.165, 0.062, 0.85, Vector2(5.0, 0.035))
	s.paint(Surface.BONE, bone)
	s.limb(Vector3(0.0, 1.32, 0.0), Vector3(0.0, 1.47, 0.045), 0.032, 0.032)


func _add_skull(s: Sculpture) -> void:
	s.refine(1.5)
	s.melt(0.03)
	s.egg(Vector3(0.0, 1.60, 0.055), Vector3(0.122, 0.12, 0.138))
	s.block(Vector3(0.0, 1.515, 0.125), Vector3(0.115, 0.09, 0.09), Vector3.ZERO, 1.25, 0.02)
	for side in SIDES:
		s.limb(Vector3(0.018 * side, 1.622, 0.182), Vector3(0.092 * side, 1.632, 0.140), 0.017, 0.014)
	s.melt(0.008)
	s.block(Vector3(0.0, 1.448, 0.125), Vector3(0.1, 0.035, 0.1), Vector3(8.0, 0.0, 0.0), 1.1, 0.014)
	s.paint(Surface.VOID, hollow)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.049 * side, 1.585, 0.18), Vector3(0.036, 0.030, 0.06), Vector3(0.0, 0.0, -16.0 * side))
			s.egg(Vector3(0.10 * side, 1.52, 0.09), Vector3(0.026, 0.04, 0.05))
		s.egg(Vector3(0.0, 1.535, 0.18), Vector3(0.016, 0.024, 0.03))
		s.block(Vector3(0.0, 1.475, 0.16), Vector3(0.095, 0.014, 0.07))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, eye)
	for side in SIDES:
		s.egg(Vector3(0.050 * side, 1.580, 0.142), Vector3(0.0115, 0.010, 0.012))
	s.refine(1.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing * side)
	var elbow := Vector3(0.265 * side, 1.03, -0.06)
	var wrist := Vector3(0.275 * side, 0.93, 0.15)
	s.paint(Surface.BONE, bone)
	s.melt(0.012)
	s.egg(Vector3(0.215 * side, 1.29, 0.0), Vector3(0.05, 0.05, 0.05))
	s.limb(Vector3(0.215 * side, 1.28, 0.0), elbow, 0.034, 0.029)
	s.egg(elbow, Vector3(0.04, 0.04, 0.04))
	s.limb(elbow, wrist, 0.03, 0.025)
	s.egg(wrist + Vector3(0.0, 0.0, 0.05), Vector3(0.035, 0.04, 0.05))
	s.melt(0.0)
	if side < 0.0:
		for finger in 3:
			var knuckle := wrist + Vector3(0.022 * (finger - 1), -0.005, 0.08)
			s.limb(knuckle, knuckle + Vector3(0.012 * (finger - 1), -0.065, 0.045), 0.0125, 0.0105)
		s.paint(Surface.METAL, rust)
		s.egg(Vector3(-0.22, 1.32, 0.0), Vector3(0.095, 0.07, 0.105), Vector3(0.0, 0.0, 26.0))
	s.stop_moving()


func _add_sword(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing)
	var hand := Vector3(0.275, 0.925, 0.21)
	var way := Vector3(0.1, 0.62, 0.72).normalized()
	s.paint(Surface.LEATHER, grip)
	s.limb(hand - way * 0.1, hand + way * 0.07, 0.02, 0.02)
	s.paint(Surface.METAL, rust)
	s.limb(hand + way * 0.08 - Vector3(0.095, 0.0, 0.0), hand + way * 0.08 + Vector3(0.095, 0.0, 0.0), 0.018, 0.018)
	s.blade(hand + way * 0.08, hand + way * 0.76, 0.088, 0.032, Vector3(0.0, -0.7, 0.6), 0.35)
	s.carve(func() -> void:
		s.egg(hand + way * 0.36 + Vector3(0.05, 0.0, 0.0), Vector3(0.022, 0.03, 0.05))
		s.egg(hand + way * 0.52 - Vector3(0.05, 0.0, 0.0), Vector3(0.022, 0.026, 0.05))
	)
	s.stop_moving()
