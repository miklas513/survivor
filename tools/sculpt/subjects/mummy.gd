extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const LINEN := Color(0.55, 0.51, 0.43)
const OLD_LINEN := Color(0.33, 0.285, 0.225)
const STAIN := Color(0.24, 0.17, 0.13)
const FLESH := Color(0.20, 0.125, 0.09)
const BONE := Color(0.58, 0.49, 0.34)
const HOLLOW := Color(0.025, 0.018, 0.015)
const EYE := Color(0.40, 0.95, 0.80)
const SIZE := 1.09
const HIP_HEIGHT := 0.86
const KNEE_HEIGHT := 0.46
const SHOULDER_HEIGHT := 1.36
const LEG_SWING := 0.42
const ARM_SWING := 0.18


func build(s: Sculpture) -> void:
	s.cell = 0.0130 * SIZE
	s.triangles = 1500
	s.scale_everything(SIZE)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_torso(s)
	_add_head(s)
	for side in SIDES:
		_add_arm(s, side)


func get_look() -> Dictionary:
	return {"brightness": 1.55, "rim_strength": 0.8, "rim_color": Color(0.74, 0.78, 0.84), "eye_glow": 1.8}


func _wrap(s: Sculpture, from: Vector3, to: Vector3, wide_from: float, wide_to: float, bands: int, flat := 1.0) -> void:
	var along := (to - from).normalized()
	for band in bands:
		var share := (band + 0.5) / bands
		var wide := lerpf(wide_from, wide_to, share)
		var tilt: float = [17.0, -14.0, 6.0, -22.0][band % 4]
		var turn := Quaternion(Vector3.UP, along).get_euler() * 180.0 / PI
		s.paint(Surface.CLOTH, [LINEN, STAIN, OLD_LINEN, LINEN.darkened(0.2)][band % 4], 1.5)
		s.hoop(from.lerp(to, share), Vector2(wide, wide * flat), [0.024, 0.017, 0.021][band % 3], turn + Vector3(tilt * 0.5, 0.0, tilt))


func _add_leg(s: Sculpture, side: float) -> void:
	var hip := Vector3(0.100 * side, 0.86, 0.0)
	var knee := Vector3(0.140 * side, 0.47, 0.04)
	var ankle := Vector3(0.145 * side, 0.09, -0.02)
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.melt(0.014)
	s.paint(Surface.CLOTH, OLD_LINEN, 1.4)
	s.limb(hip, knee, 0.094, 0.068)
	_wrap(s, hip, knee, 0.090, 0.064, 4)
	s.bend_from(KNEE_HEIGHT, 0.55 * side)
	s.paint(Surface.SKIN if side > 0.0 else Surface.CLOTH, FLESH if side > 0.0 else OLD_LINEN, 0.8)
	s.limb(knee, ankle, 0.066, 0.040)
	_wrap(s, knee, ankle, 0.066, 0.046, 3 if side > 0.0 else 4)
	s.paint(Surface.CLOTH, STAIN, 1.3)
	s.limb(ankle + Vector3(0.0, -0.030, -0.04), ankle + Vector3(0.020 * side, -0.045, 0.17), 0.048, 0.038)
	s.melt(0.0)
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.melt(0.02)
	s.paint(Surface.CLOTH, OLD_LINEN, 1.4)
	s.egg(Vector3(0.0, 0.90, 0.0), Vector3(0.170, 0.110, 0.115))
	s.egg(Vector3(0.0, 1.22, -0.01), Vector3(0.200, 0.205, 0.135))
	s.paint(Surface.SKIN, FLESH, 0.9)
	s.egg(Vector3(0.0, 1.04, 0.005), Vector3(0.130, 0.130, 0.100))
	_wrap(s, Vector3(0.0, 0.86, 0.0), Vector3(0.0, 1.02, 0.0), 0.164, 0.142, 2, 0.74)
	_wrap(s, Vector3(0.0, 1.10, -0.01), Vector3(0.0, 1.38, -0.01), 0.172, 0.176, 4, 0.70)
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.egg(Vector3(0.075, 1.200, 0.130), Vector3(0.070, 0.085, 0.060), Vector3(0.0, 0.0, 20.0))
	)
	s.paint(Surface.BONE, BONE)
	for rib in 3:
		s.limb(Vector3(0.010, 1.150 + 0.045 * rib, 0.110), Vector3(0.145, 1.165 + 0.045 * rib, 0.080), 0.013, 0.011)
	s.drape_from(HIP_HEIGHT, LEG_SWING * 0.7)
	for strip: Array in [[Vector3(0.11, 0.92, 0.10), Vector3(0.02, -0.52, 0.06), LINEN], [Vector3(-0.13, 0.90, 0.05), Vector3(-0.05, -0.40, 0.02), OLD_LINEN], [Vector3(-0.04, 0.95, -0.11), Vector3(0.03, -0.62, -0.10), LINEN]]:
		var root: Vector3 = strip[0]
		var way: Vector3 = strip[1]
		s.paint(Surface.CLOTH, strip[2], 1.5)
		s.path([root, root + way * 0.55, root + way + Vector3(0.03, 0.0, 0.0)], [0.050, 0.046, 0.020], 0.42, Vector3(root.x, 0.0, root.z))
	s.stop_moving()


func _add_head(s: Sculpture) -> void:
	var middle := Vector3(0.0, 1.605, 0.070)
	s.melt(0.02)
	s.paint(Surface.SKIN, FLESH, 0.8)
	s.limb(Vector3(0.0, 1.36, 0.0), Vector3(0.0, 1.50, 0.045), 0.060, 0.056)
	s.refine(1.5)
	s.egg(middle, Vector3(0.112, 0.132, 0.125))
	s.egg(middle + Vector3(0.0, -0.095, 0.055), Vector3(0.070, 0.055, 0.060))
	s.melt(0.008)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(middle + Vector3(0.046 * side, -0.005, 0.118), Vector3(0.036, 0.030, 0.050))
		s.egg(middle + Vector3(0.0, -0.045, 0.125), Vector3(0.013, 0.022, 0.030))
		s.egg(middle + Vector3(0.0, -0.105, 0.115), Vector3(0.042, 0.018, 0.040))
	)
	s.melt(0.004)
	for band: Array in [[0.075, 16.0, -8.0], [0.115, -10.0, 12.0], [0.035, -14.0, 24.0]]:
		s.paint(Surface.CLOTH, LINEN if band[1] > 0.0 else OLD_LINEN, 1.5)
		s.hoop(middle + Vector3(0.0, band[0], -0.012), Vector2(0.104, 0.112), 0.030, Vector3(band[2], 0.0, band[1]))
	s.paint(Surface.CLOTH, LINEN, 1.5)
	s.egg(middle + Vector3(0.0, 0.070, -0.030), Vector3(0.112, 0.085, 0.118))
	s.hoop(middle + Vector3(0.0, -0.090, 0.0), Vector2(0.092, 0.108), 0.024, Vector3(-16.0, 0.0, -10.0))
	s.path([middle + Vector3(-0.08, -0.02, -0.10), middle + Vector3(-0.12, -0.20, -0.15), middle + Vector3(-0.10, -0.40, -0.14)], [0.036, 0.034, 0.012], 0.4, Vector3.FORWARD)
	s.melt(0.0)
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(middle + Vector3(0.046 * side, -0.004, 0.086), Vector3(0.014, 0.012, 0.012))
	s.refine(1.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	var is_raised := side > 0.0
	var shoulder := Vector3(0.240 * side, 1.35, 0.0)
	var elbow := Vector3(0.405 * side, 1.17, 0.09) if is_raised else Vector3(0.390 * side, 1.09, 0.02)
	var wrist := Vector3(0.330 * side, 1.28, 0.37) if is_raised else Vector3(0.420 * side, 0.92, 0.20)
	s.melt(0.014)
	s.paint(Surface.CLOTH, LINEN, 1.4)
	s.egg(shoulder, Vector3(0.078, 0.072, 0.080))
	s.limb(shoulder, elbow, 0.062, 0.050)
	s.paint(Surface.SKIN, FLESH, 0.8)
	s.limb(elbow, wrist, 0.050, 0.036)
	_wrap(s, shoulder, elbow, 0.060, 0.052, 3)
	_wrap(s, elbow, wrist, 0.050, 0.040, 3)
	s.paint(Surface.SKIN, FLESH, 0.8)
	var way := (wrist - elbow).normalized()
	s.egg(wrist + way * 0.050, Vector3(0.040, 0.030, 0.048))
	s.melt(0.004)
	for finger in 4:
		var root := wrist + way * 0.075 + Vector3(0.022 * (finger - 1.5), 0.0, 0.0)
		s.path([root, root + way * 0.060 + Vector3(0.006 * (finger - 1.5), 0.010, 0.0), root + way * 0.095 - Vector3.UP * 0.050], [0.015, 0.013, 0.005])
	s.paint(Surface.CLOTH, LINEN, 1.5)
	var knot := elbow.lerp(wrist, 0.45)
	s.path([knot, knot + Vector3(0.015 * side, -0.20, 0.01), knot + Vector3(0.030 * side, -0.42, -0.03)], [0.042, 0.038, 0.010], 0.4, Vector3(side, 0.0, 0.3))
	s.melt(0.0)
	s.stop_moving()
