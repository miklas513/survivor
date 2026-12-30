extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const HOLLOW := Color(0.05, 0.02, 0.02)
const HIP_HEIGHT := 0.76
const KNEE_HEIGHT := 0.42
const SHOULDER_HEIGHT := 1.26
const FLIGHT_HEIGHT := 1.32

var skin := Color(0.60, 0.55, 0.50)
var limbs := Color(0.40, 0.34, 0.32)
var claws := Color(0.16, 0.13, 0.11)
var fangs := Color(0.76, 0.68, 0.50)
var horn := Color(0.22, 0.19, 0.18)
var glow := Color(1.0, 0.25, 0.10)
var surface := Surface.SKIN
var relief := 0.8
var size := 1.1
var bulk := 1.0
var wing_span := 0.0
var has_horns := true
var triangles := 1300
var leg_swing := 0.55
var arm_swing := 0.45
var stoop := 0.0


func build(s: Sculpture) -> void:
	s.cell = 0.0135 * size
	s.triangles = triangles
	s.scale_everything(size)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	add_clothes(s)
	s.place(_lean(HIP_HEIGHT, stoop))
	_add_torso(s)
	add_chest(s)
	s.place(_lean(HIP_HEIGHT, stoop) * _lean(SHOULDER_HEIGHT, -stoop * 0.7))
	_add_head(s)
	s.place(_lean(HIP_HEIGHT, stoop) * _lean(SHOULDER_HEIGHT, -stoop))
	for side in SIDES:
		_add_arm(s, side)
	if wing_span > 0.0:
		s.flap_from(FLIGHT_HEIGHT, 0.4)
		for side in SIDES:
			_add_wing(s, side)
		s.stop_moving()
	s.reset_place()


func _lean(height: float, degrees: float) -> Transform3D:
	var joint := Vector3.UP * height
	var turn := Basis(Vector3.RIGHT, deg_to_rad(degrees))
	return Transform3D(turn, joint - turn * joint)


func add_clothes(_s: Sculpture) -> void:
	pass


func add_chest(_s: Sculpture) -> void:
	pass


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, leg_swing * side)
	s.paint(surface, limbs, relief)
	s.melt(0.03)
	s.limb(Vector3(0.11 * side, 0.76, -0.03), Vector3(0.19 * side, 0.45, 0.10), 0.105 * bulk, 0.072 * bulk)
	s.bend_from(KNEE_HEIGHT, 0.6 * side)
	s.limb(Vector3(0.19 * side, 0.44, 0.10), Vector3(0.19 * side, 0.20, -0.08), 0.068 * bulk, 0.045 * bulk)
	s.limb(Vector3(0.19 * side, 0.20, -0.08), Vector3(0.195 * side, 0.05, 0.02), 0.045 * bulk, 0.045 * bulk)
	s.melt(0.012)
	for toe in 3:
		var spread := 0.052 * (toe - 1)
		s.limb(Vector3(0.195 * side + spread * 0.5, 0.05, 0.03), Vector3(0.20 * side + spread * 1.5, 0.028, 0.15), 0.036, 0.022)
	s.paint(Surface.BONE, claws)
	for toe in 3:
		var spread := 0.052 * (toe - 1)
		s.limb(Vector3(0.20 * side + spread * 1.5, 0.034, 0.145), Vector3(0.20 * side + spread * 1.8, 0.012, 0.215), 0.018, 0.004)
	s.melt(0.0)
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.paint(surface, skin, relief)
	s.melt(0.05)
	s.egg(Vector3(0.0, 0.80, -0.03), Vector3(0.160, 0.120, 0.120) * bulk)
	s.egg(Vector3(0.0, 0.97, 0.01), Vector3(0.150, 0.150, 0.120) * bulk)
	s.egg(Vector3(0.0, 1.17, 0.02), Vector3(0.240, 0.165, 0.170) * bulk, Vector3(18.0, 0.0, 0.0))
	s.egg(Vector3(0.0, 1.24, -0.09), Vector3(0.210, 0.130, 0.130) * bulk)
	s.melt(0.018)
	for rib in 3:
		for side in SIDES:
			s.limb(Vector3(0.035 * side, 1.02 + 0.055 * rib, 0.145 * bulk), Vector3(0.165 * bulk * side, 1.05 + 0.055 * rib, 0.055), 0.017, 0.013)
	for knob in 4:
		s.egg(Vector3(0.0, 0.92 + 0.11 * knob, (-0.13 - 0.028 * knob) * bulk), Vector3(0.026, 0.034, 0.030))
	s.melt(0.0)


func _add_head(s: Sculpture) -> void:
	s.refine(1.45)
	s.paint(surface, skin, relief)
	s.melt(0.028)
	s.limb(Vector3(0.0, 1.27, 0.05), Vector3(0.0, 1.38, 0.17), 0.085, 0.070)
	s.egg(Vector3(0.0, 1.46, 0.19), Vector3(0.108, 0.112, 0.128))
	s.block(Vector3(0.0, 1.375, 0.265), Vector3(0.105, 0.070, 0.090), Vector3(10.0, 0.0, 0.0), 1.15, 0.02)
	s.melt(0.012)
	for side in SIDES:
		s.limb(Vector3(0.014 * side, 1.475, 0.312), Vector3(0.095 * side, 1.505, 0.255), 0.022, 0.015)
		s.egg(Vector3(0.076 * side, 1.415, 0.262), Vector3(0.026, 0.024, 0.036))
		s.limb(Vector3(0.095 * side, 1.46, 0.16), Vector3(0.190 * side, 1.52, 0.08), 0.034, 0.005, 0.5)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.046 * side, 1.452, 0.312), Vector3(0.028, 0.017, 0.040), Vector3(0.0, 0.0, 20.0 * side))
			s.egg(Vector3(0.013 * side, 1.415, 0.325), Vector3(0.007, 0.015, 0.02))
		s.block(Vector3(0.0, 1.365, 0.310), Vector3(0.100, 0.034, 0.10), Vector3(8.0, 0.0, 0.0))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.046 * side, 1.450, 0.282), Vector3(0.014, 0.009, 0.012))
	s.paint(Surface.BONE, fangs)
	for tooth in 4:
		var place := Vector3(0.027 * (tooth - 1.5), 1.386, 0.312 - 0.010 * absf(tooth - 1.5))
		s.limb(place, place + Vector3(0.0, -0.034, 0.0), 0.011, 0.003)
	if has_horns:
		_add_horns(s)
	s.refine(1.0)


func _add_horns(s: Sculpture) -> void:
	s.paint(Surface.BONE, horn)
	s.melt(0.008)
	for side in SIDES:
		s.path(
			[Vector3(0.060 * side, 1.54, 0.18), Vector3(0.135 * side, 1.63, 0.13), Vector3(0.170 * side, 1.74, 0.05), Vector3(0.150 * side, 1.83, -0.03)],
			[0.036, 0.032, 0.022, 0.005]
		)
	s.melt(0.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing * side, _get_shoulder_depth())
	s.strike_with_arm(side)
	var shoulder := Vector3(0.255 * bulk * side, 1.24, 0.0)
	var elbow := Vector3((0.215 + 0.15 * bulk) * side, 0.96, -0.02)
	var wrist := Vector3((0.205 + 0.15 * bulk) * side, 0.72, 0.17)
	s.paint(surface, skin, relief)
	s.melt(0.03)
	s.egg(shoulder, Vector3(0.092, 0.090, 0.095) * bulk)
	s.limb(shoulder, elbow, 0.074 * bulk, 0.052 * bulk)
	s.strike_with_forearm(side)
	s.paint(surface, limbs, relief)
	s.limb(elbow, wrist, 0.056 * bulk, 0.044 * bulk)
	s.egg(wrist + Vector3(0.0, -0.035, 0.025), Vector3(0.052, 0.055, 0.050))
	s.melt(0.010)
	for finger in 4:
		var spread := 0.034 * (finger - 1.5)
		var knuckle := wrist + Vector3(spread, -0.070, 0.040)
		s.paint(surface, limbs, relief)
		s.limb(knuckle, knuckle + Vector3(spread * 0.3, -0.070, 0.035), 0.018, 0.014)
		s.paint(Surface.BONE, claws)
		s.limb(knuckle + Vector3(spread * 0.3, -0.065, 0.035), knuckle + Vector3(spread * 0.4, -0.150, 0.045), 0.014, 0.003)
	s.melt(0.0)
	s.stop_moving()


func _add_wing(s: Sculpture, side: float) -> void:
	var root := Vector3(0.13 * side, 1.30, -0.17)
	var wrist := Vector3(0.50 * wing_span * side, 1.66, -0.26)
	var tip := Vector3(1.02 * wing_span * side, 1.42, -0.34)
	s.paint(surface, limbs, relief)
	s.melt(0.012)
	s.path([root, wrist, tip], [0.048, 0.036, 0.008])
	s.limb(wrist, wrist + Vector3(0.02 * side, 0.12, 0.02), 0.026, 0.004)
	var ends: Array[Vector3] = [
		tip, Vector3(0.80 * wing_span * side, 1.02, -0.32), Vector3(0.52 * wing_span * side, 0.90, -0.30), Vector3(0.24 * side, 0.92, -0.22)
	]
	for index in ends.size():
		s.limb(wrist, ends[index], 0.022, 0.007)
	s.paint(surface, skin.darkened(0.15), relief)
	s.melt(0.02)
	for index in ends.size() - 1:
		var middle := (ends[index] + ends[index + 1]) * 0.5
		s.limb(wrist, middle.lerp(wrist, 0.14), 0.030, 0.150 * wing_span, 0.10, Vector3(0.0, 0.0, 1.0))
	s.limb(root, wrist.lerp(ends[3], 0.55), 0.06, 0.13, 0.12, Vector3(0.0, 0.0, 1.0))
	s.melt(0.0)


func _get_shoulder_depth() -> float:
	return sin(deg_to_rad(stoop)) * (SHOULDER_HEIGHT - HIP_HEIGHT)
