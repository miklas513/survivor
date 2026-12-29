extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const HOLLOW := Color(0.05, 0.015, 0.015)
const GUM := Color(0.30, 0.09, 0.09)
const TOOTH := Color(0.74, 0.66, 0.48)
const HIP_HEIGHT := 0.76
const KNEE_HEIGHT := 0.42
const SHOULDER_HEIGHT := 1.40
const LEG_SWING := 0.5
const ARM_SWING := 0.42
const MANTLE := 15
const WAIST := 11

var fur := Color(0.60, 0.54, 0.44)
var under_fur := Color(0.36, 0.30, 0.24)
var back_fur := Color(0.46, 0.41, 0.35)
var skin := Color(0.27, 0.25, 0.28)
var claw := Color(0.15, 0.12, 0.11)
var horn := Color(0.27, 0.21, 0.16)
var glow := Color(1.0, 0.72, 0.30)
var size := 1.0
var triangles := 1500
var horn_length := 1.0


func build(s: Sculpture) -> void:
	s.cell = 0.0145 * size
	s.triangles = triangles
	s.scale_everything(size)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_torso(s)
	add_clothes(s)
	_add_head(s)
	for side in SIDES:
		_add_arm(s, side)


func add_clothes(_s: Sculpture) -> void:
	pass


func add_forearm(_s: Sculpture, _side: float) -> void:
	pass


func _add_hank(s: Sculpture, root: Vector3, way: Vector3, width: float, color: Color) -> void:
	s.paint(Surface.FUR, color, 1.5)
	var facing := Vector3(root.x, 0.0, root.z)
	s.path([root, root + way * 0.55, root + way + Vector3(way.z, 0.0, -way.x) * 0.25], [width, width * 0.72, 0.006], 0.55, facing)


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.paint(Surface.FUR, under_fur, 1.7)
	s.melt(0.03)
	s.limb(Vector3(0.16 * side, 0.78, -0.02), Vector3(0.24 * side, 0.42, 0.09), 0.150, 0.105)
	s.bend_from(KNEE_HEIGHT, 0.55 * side)
	s.limb(Vector3(0.24 * side, 0.42, 0.09), Vector3(0.235 * side, 0.13, -0.03), 0.105, 0.070)
	s.melt(0.0)
	for tuft in 5:
		var angle := TAU * tuft / 5.0 + 0.5
		var out := Vector3(cos(angle), 0.0, sin(angle)) * 0.085
		_add_hank(s, Vector3(0.24 * side, 0.36 - 0.03 * (tuft % 2), 0.05) + out, Vector3(out.x * 0.5, -0.24, out.z * 0.5), 0.045, under_fur if tuft % 2 == 0 else fur)
	s.paint(Surface.SKIN, skin, 0.4)
	s.melt(0.012)
	s.egg(Vector3(0.24 * side, 0.060, 0.045), Vector3(0.085, 0.058, 0.145))
	for toe in 3:
		s.limb(Vector3((0.19 + 0.052 * toe) * side, 0.045, 0.15), Vector3((0.18 + 0.066 * toe) * side, 0.032, 0.225), 0.036, 0.026)
	s.melt(0.0)
	s.paint(Surface.BONE, claw)
	for toe in 3:
		s.limb(Vector3((0.18 + 0.066 * toe) * side, 0.040, 0.225), Vector3((0.176 + 0.072 * toe) * side, 0.012, 0.300), 0.019, 0.003)
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.paint(Surface.FUR, under_fur, 1.6)
	s.melt(0.05)
	s.egg(Vector3(0.0, 0.82, -0.02), Vector3(0.235, 0.170, 0.190))
	s.egg(Vector3(0.0, 1.06, 0.01), Vector3(0.255, 0.220, 0.205))
	s.paint(Surface.FUR, back_fur, 1.5)
	s.egg(Vector3(0.0, 1.34, -0.04), Vector3(0.350, 0.230, 0.235))
	s.egg(Vector3(0.0, 1.50, -0.12), Vector3(0.270, 0.160, 0.180))
	s.melt(0.02)
	s.paint(Surface.SKIN, skin, 0.4)
	for side in SIDES:
		s.egg(Vector3(0.105 * side, 1.265, 0.165), Vector3(0.125, 0.100, 0.075), Vector3(-8.0, 10.0 * side, -8.0 * side))
	s.egg(Vector3(0.0, 1.02, 0.170), Vector3(0.125, 0.170, 0.060))
	s.melt(0.008)
	for rib in 3:
		for side in SIDES:
			s.limb(Vector3(0.025 * side, 0.985 + 0.060 * rib, 0.226), Vector3(0.150 * side, 1.010 + 0.060 * rib, 0.175), 0.016, 0.012)
	s.melt(0.0)
	for tuft in MANTLE:
		var angle := TAU * tuft / MANTLE + 0.2
		var out := Vector3(cos(angle) * 0.340, 0.0, sin(angle) * 0.215 - 0.03)
		var tall := 1.42 + 0.05 * sin(tuft * 2.3)
		if out.z > 0.10 and absf(out.x) < 0.20:
			continue
		_add_hank(s, Vector3(out.x, tall, out.z), Vector3(out.x * 0.25, -0.34 - 0.07 * (tuft % 3), out.z * 0.30), 0.075, [fur, back_fur, under_fur][tuft % 3])
	for tuft in WAIST:
		var angle := TAU * tuft / WAIST
		var out := Vector3(cos(angle) * 0.225, 0.0, sin(angle) * 0.185 - 0.01)
		_add_hank(s, Vector3(out.x, 0.90, out.z), Vector3(out.x * 0.25, -0.26 - 0.06 * (tuft % 3), out.z * 0.25), 0.060, fur if tuft % 3 == 0 else under_fur)


func _add_head(s: Sculpture) -> void:
	s.refine(1.45)
	s.paint(Surface.FUR, fur, 1.3)
	s.melt(0.025)
	s.egg(Vector3(0.0, 1.600, 0.185), Vector3(0.135, 0.145, 0.150))
	s.paint(Surface.SKIN, skin, 0.4)
	s.egg(Vector3(0.0, 1.560, 0.270), Vector3(0.105, 0.115, 0.080))
	s.block(Vector3(0.0, 1.510, 0.335), Vector3(0.130, 0.080, 0.095), Vector3(8.0, 0.0, 0.0), 0.9, 0.025)
	s.melt(0.012)
	s.block(Vector3(0.0, 1.412, 0.300), Vector3(0.150, 0.050, 0.130), Vector3(18.0, 0.0, 0.0), 1.0, 0.020)
	for side in SIDES:
		s.limb(Vector3(0.010 * side, 1.612, 0.345), Vector3(0.115 * side, 1.650, 0.275), 0.028, 0.020)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.052 * side, 1.582, 0.350), Vector3(0.030, 0.018, 0.040), Vector3(0.0, 0.0, 18.0 * side))
			s.egg(Vector3(0.018 * side, 1.532, 0.390), Vector3(0.010, 0.014, 0.020))
		s.block(Vector3(0.0, 1.448, 0.350), Vector3(0.120, 0.048, 0.150), Vector3(10.0, 0.0, 0.0))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.052 * side, 1.581, 0.322), Vector3(0.015, 0.010, 0.012))
	s.paint(Surface.BONE, TOOTH)
	for tooth in 5:
		var across := 0.026 * (tooth - 2)
		s.limb(Vector3(across, 1.476, 0.376), Vector3(across, 1.440, 0.380), 0.010, 0.002)
	for side in SIDES:
		s.path([Vector3(0.058 * side, 1.425, 0.345), Vector3(0.072 * side, 1.480, 0.385), Vector3(0.066 * side, 1.545, 0.392)], [0.019, 0.016, 0.003])
	for tuft in 9:
		var angle := PI * (tuft / 8.0) + PI
		var out := Vector3(cos(angle) * 0.125, sin(angle) * -0.120, 0.0)
		_add_hank(s, Vector3(out.x, 1.575 + out.y * 0.75, 0.215), Vector3(out.x * 0.9, -0.19 + out.y * 0.5, -0.05), 0.042, fur if tuft % 2 == 0 else back_fur)
	for tuft in 3:
		_add_hank(s, Vector3(0.050 * (tuft - 1), 1.400, 0.315), Vector3(0.02 * (tuft - 1), -0.17 + 0.03 * absf(tuft - 1), 0.0), 0.034, back_fur)
	_add_horns(s)
	s.refine(1.0)


func _add_horns(s: Sculpture) -> void:
	s.paint(Surface.BONE, horn)
	s.melt(0.006)
	for side in SIDES:
		var reach := horn_length * (1.0 if side > 0.0 else 0.86)
		var root := Vector3(0.095 * side, 1.665, 0.175)
		s.path(
			[root, root + Vector3(0.130 * side, 0.060, -0.020) * reach, root + Vector3(0.215 * side, 0.020, 0.060) * reach, root + Vector3(0.225 * side, -0.010, 0.190) * reach],
			[0.052, 0.045, 0.031, 0.005]
		)
	s.melt(0.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	var shoulder := Vector3(0.355 * side, 1.38, -0.02)
	var elbow := Vector3(0.560 * side, 1.00, -0.04)
	var wrist := Vector3(0.545 * side, 0.60, 0.15)
	s.paint(Surface.FUR, fur, 1.5)
	s.melt(0.03)
	s.egg(shoulder, Vector3(0.150, 0.145, 0.150))
	s.limb(shoulder, elbow, 0.125, 0.090)
	s.limb(elbow, wrist, 0.098, 0.068)
	s.melt(0.0)
	for tuft in 6:
		var share := tuft / 5.0
		var place := elbow.lerp(wrist, share * 0.85)
		var out := Vector3(side * (0.055 if tuft % 2 == 0 else -0.02), 0.0, -0.065)
		_add_hank(s, place + out, Vector3(0.03 * side, -0.21, -0.05), 0.046, under_fur if tuft % 2 == 0 else fur)
	for tuft in 4:
		var angle := TAU * tuft / 4.0 + 0.4
		_add_hank(s, shoulder + Vector3(cos(angle) * 0.10 + 0.03 * side, 0.02, sin(angle) * 0.12), Vector3(0.09 * side, -0.27, sin(angle) * 0.04), 0.062, back_fur if tuft % 2 == 0 else fur)
	s.paint(Surface.SKIN, skin, 0.4)
	s.melt(0.012)
	s.egg(wrist + Vector3(0.0, -0.055, 0.025), Vector3(0.068, 0.072, 0.056))
	for finger in 4:
		var spread := 0.040 * (finger - 1.5)
		var knuckle := wrist + Vector3(spread, -0.110, 0.045)
		s.paint(Surface.SKIN, skin, 0.4)
		s.limb(knuckle, knuckle + Vector3(spread * 0.35, -0.085, 0.035), 0.024, 0.018)
	s.melt(0.0)
	s.paint(Surface.BONE, claw)
	for finger in 4:
		var spread := 0.040 * (finger - 1.5)
		var tip := wrist + Vector3(spread * 1.35, -0.190, 0.080)
		s.limb(tip, tip + Vector3(spread * 0.2, -0.115, 0.045), 0.018, 0.003)
	add_forearm(s, side)
	s.stop_moving()
