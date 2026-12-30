extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const GOLD := Color(0.62, 0.41, 0.12)
const OLD_GOLD := Color(0.34, 0.215, 0.075)
const LAPIS := Color(0.045, 0.105, 0.320)
const LINEN := Color(0.62, 0.575, 0.49)
const OLD_LINEN := Color(0.30, 0.255, 0.21)
const FLESH := Color(0.165, 0.110, 0.085)
const BONE := Color(0.64, 0.55, 0.39)
const SUN := Color(0.30, 0.045, 0.025)
const HOLLOW := Color(0.020, 0.016, 0.018)
const SOUL := Color(0.36, 1.0, 0.82)
const SIZE := 1.72
const HIP_HEIGHT := 0.90
const SHOULDER_HEIGHT := 1.43
const LEG_SWING := 0.38
const ARM_SWING := 0.16
const WING_HEIGHT := 1.35
const WING_FLAP := 0.07
const FEATHERS := 9
const LOST_FEATHERS: Array[int] = [3, 11, 12]
const HEAD := Vector3(0.0, 1.690, 0.075)


func build(s: Sculpture) -> void:
	s.cell = 0.0145 * SIZE
	s.triangles = 3300
	s.texture_size = 512
	s.scale_everything(SIZE)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_robe(s)
	_add_torso(s)
	_add_head(s)
	_add_nemes(s)
	_add_crown(s)
	_add_staff_arm(s)
	_add_casting_arm(s)
	for side in SIDES:
		_add_wing(s, side)


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 1.0, "rim_color": Color(0.90, 0.72, 0.46), "eye_glow": 2.1}


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.melt(0.012)
	s.paint(Surface.CLOTH, OLD_LINEN, 1.5)
	s.limb(Vector3(0.105 * side, 0.90, 0.0), Vector3(0.140 * side, 0.48, 0.05), 0.095, 0.066)
	s.limb(Vector3(0.140 * side, 0.48, 0.05), Vector3(0.145 * side, 0.09, 0.0), 0.062, 0.046)
	s.melt(0.0)
	s.paint(Surface.METAL, GOLD)
	s.limb(Vector3(0.142 * side, 0.45, 0.065), Vector3(0.146 * side, 0.16, 0.025), 0.072, 0.056)
	s.egg(Vector3(0.140 * side, 0.485, 0.080), Vector3(0.070, 0.066, 0.060))
	s.paint(Surface.CLOTH, LINEN, 1.4)
	s.limb(Vector3(0.146 * side, 0.055, -0.04), Vector3(0.165 * side, 0.040, 0.19), 0.052, 0.040)
	s.stop_moving()


func _add_robe(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, LEG_SWING * 0.6)
	s.paint(Surface.CLOTH, OLD_LINEN, 1.7)
	s.skirt(Vector3(0.0, 0.42, -0.02), Vector3(0.0, 1.00, 0.0), 0.285, 0.165, 0.82, Vector2(9.0, 0.040))
	s.melt(0.010)
	for strip in 7:
		var angle := PI * (0.10 + 0.80 * strip / 6.0)
		var out := Vector3(cos(angle), 0.0, -sin(angle))
		var tall := 0.10 + 0.09 * (strip % 3)
		s.paint(Surface.CLOTH, LINEN if strip % 2 == 0 else OLD_LINEN, 1.6)
		s.path([out * 0.150 + Vector3.UP * 1.36, out * 0.250 + Vector3.UP * 0.80, out * 0.400 + Vector3.UP * (0.30 + tall * 0.5), out * 0.560 + Vector3.UP * tall], [0.080, 0.088, 0.076, 0.012], 0.36, out)
	s.melt(0.0)
	s.paint(Surface.METAL, GOLD)
	s.block(Vector3(0.0, 0.690, 0.262), Vector3(0.150, 0.46, 0.030), Vector3(-10.0, 0.0, 0.0), 0.74, 0.006)
	s.paint(Surface.LEATHER, LAPIS)
	for bar in 4:
		s.block(Vector3(0.0, 0.540 + 0.100 * bar, 0.300 - 0.018 * bar), Vector3(0.105 - 0.008 * bar, 0.052, 0.022), Vector3(-10.0, 0.0, 0.0))
	for side in SIDES:
		s.paint(Surface.LEATHER, LAPIS)
		s.path([Vector3(0.120 * side, 0.94, 0.170), Vector3(0.165 * side, 0.68, 0.250), Vector3(0.170 * side, 0.44, 0.285)], [0.040, 0.044, 0.026], 0.4)
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.melt(0.022)
	s.paint(Surface.SKIN, FLESH, 0.9)
	s.egg(Vector3(0.0, 1.280, -0.010), Vector3(0.215, 0.215, 0.140))
	s.egg(Vector3(0.0, 1.080, 0.0), Vector3(0.130, 0.150, 0.100))
	s.limb(Vector3(0.0, 1.42, 0.0), Vector3(0.0, 1.58, 0.05), 0.066, 0.060)
	s.melt(0.006)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.egg(Vector3(0.0, 1.170, 0.130), Vector3(0.090, 0.110, 0.060))
	)
	s.melt(0.0)
	s.paint(Surface.BONE, BONE)
	for side in SIDES:
		for rib in 4:
			var height := 1.095 + 0.052 * rib
			s.path([Vector3(0.150 * side, height + 0.030, 0.050), Vector3(0.090 * side, height, 0.125), Vector3(0.024 * side, height + 0.012, 0.136)], [0.014, 0.017, 0.009])
	s.paint(Surface.GLOW, SOUL)
	s.egg(Vector3(0.0, 1.165, 0.088), Vector3(0.046, 0.060, 0.026))
	for band: Array in [[1.000, 0.140, 9.0], [1.050, 0.136, -12.0], [1.330, 0.212, 8.0]]:
		s.paint(Surface.CLOTH, LINEN, 1.5)
		s.hoop(Vector3(0.0, band[0], -0.005), Vector2(band[1], float(band[1]) * 0.72), 0.024, Vector3(0.0, 0.0, band[2]))
	s.paint(Surface.METAL, GOLD)
	s.hoop(Vector3(0.0, 0.965, 0.0), Vector2(0.178, 0.142), 0.034)
	for ring in 4:
		var is_gold := ring % 2 == 0
		s.paint(Surface.METAL if is_gold else Surface.LEATHER, GOLD if is_gold else LAPIS)
		s.hoop(Vector3(0.0, 1.400 + 0.030 * ring, 0.012), Vector2(0.262 - 0.044 * ring, 0.205 - 0.030 * ring), 0.030, Vector3(13.0, 0.0, 0.0))
	for side in SIDES:
		s.paint(Surface.METAL, OLD_GOLD)
		s.egg(Vector3(0.270 * side, 1.430, 0.0), Vector3(0.110, 0.070, 0.115), Vector3(0.0, 0.0, -24.0 * side))


func _add_head(s: Sculpture) -> void:
	s.refine(1.7)
	s.paint(Surface.METAL, GOLD, 0.4)
	s.melt(0.018)
	s.egg(HEAD, Vector3(0.106, 0.140, 0.120))
	s.egg(HEAD + Vector3(0.0, -0.090, 0.040), Vector3(0.074, 0.060, 0.075))
	s.limb(HEAD + Vector3(0.0, 0.035, 0.116), HEAD + Vector3(0.0, -0.030, 0.138), 0.013, 0.021)
	for side in SIDES:
		s.limb(HEAD + Vector3(0.018 * side, 0.060, 0.112), HEAD + Vector3(0.086 * side, 0.050, 0.074), 0.013, 0.010)
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(HEAD + Vector3(0.045 * side, 0.024, 0.112), Vector3(0.031, 0.015, 0.030), Vector3(0.0, 0.0, 14.0 * side))
		s.egg(HEAD + Vector3(0.0, -0.082, 0.116), Vector3(0.036, 0.008, 0.030))
		s.block(HEAD + Vector3(0.085, -0.065, 0.085), Vector3(0.090, 0.120, 0.100), Vector3(10.0, 24.0, 26.0))
	)
	s.melt(0.0)
	s.paint(Surface.BONE, BONE)
	s.egg(HEAD + Vector3(0.026, -0.052, 0.036), Vector3(0.068, 0.076, 0.062))
	for tooth in 3:
		s.limb(HEAD + Vector3(0.034 + 0.020 * tooth, -0.066, 0.100 - 0.010 * tooth), HEAD + Vector3(0.034 + 0.020 * tooth, -0.100, 0.094 - 0.010 * tooth), 0.010, 0.007)
	s.paint(Surface.GLOW, SOUL)
	for side in SIDES:
		s.egg(HEAD + Vector3(0.044 * side, 0.024, 0.094), Vector3(0.021, 0.010, 0.012))
	s.paint(Surface.LEATHER, LAPIS)
	s.limb(HEAD + Vector3(0.0, -0.140, 0.080), HEAD + Vector3(0.0, -0.330, 0.125), 0.026, 0.036)
	s.paint(Surface.METAL, GOLD)
	s.hoop(HEAD + Vector3(0.0, -0.240, 0.103), Vector2(0.034, 0.034), 0.010)
	s.refine(1.0)


func _add_nemes(s: Sculpture) -> void:
	for band in 6:
		var is_gold := band % 2 == 0
		s.paint(Surface.METAL if is_gold else Surface.LEATHER, GOLD if is_gold else LAPIS)
		s.block(HEAD + Vector3(0.0, 0.060 - 0.058 * band, -0.180 - 0.006 * band), Vector3(0.190 - 0.024 * band, 0.054, 0.060), Vector3(8.0, 0.0, 0.0), 1.1, 0.010)
	s.paint(Surface.LEATHER, LAPIS)
	s.egg(HEAD + Vector3(0.0, 0.050, -0.055), Vector3(0.140, 0.140, 0.135))
	for stripe in 5:
		var share := stripe / 4.0
		s.paint(Surface.METAL, GOLD if stripe % 2 == 0 else OLD_GOLD)
		s.hoop(HEAD + Vector3(0.0, 0.034 + 0.026 * sin(share * PI), 0.040 - 0.190 * share), Vector2(0.138 - 0.024 * share, 0.142 - 0.030 * share), 0.018, Vector3(78.0, 0.0, 0.0))
	s.paint(Surface.METAL, GOLD)
	s.path([HEAD + Vector3(-0.128, 0.040, 0.050), HEAD + Vector3(0.0, 0.112, 0.112), HEAD + Vector3(0.128, 0.040, 0.050)], [0.018, 0.024, 0.018])
	for side in SIDES:
		for stripe in 6:
			var is_gold := stripe % 2 == 0
			s.paint(Surface.METAL if is_gold else Surface.LEATHER, GOLD if is_gold else LAPIS)
			var wide := 0.070 + 0.014 * stripe
			s.block(HEAD + Vector3((0.150 + 0.012 * stripe) * side, 0.010 - 0.052 * stripe, 0.020 + 0.010 * stripe), Vector3(wide, 0.050, 0.100), Vector3(-6.0, 10.0 * side, 8.0 * side), 0.94, 0.010)


func _add_crown(s: Sculpture) -> void:
	s.refine(1.3)
	var top := HEAD + Vector3(0.0, 0.170, 0.010)
	s.paint(Surface.METAL, GOLD)
	s.path([HEAD + Vector3(0.0, 0.100, 0.125), HEAD + Vector3(0.0, 0.175, 0.185), HEAD + Vector3(0.0, 0.225, 0.140), HEAD + Vector3(0.0, 0.275, 0.175)], [0.017, 0.030, 0.018, 0.021])
	s.hoop(top, Vector2(0.090, 0.090), 0.024)
	for side in SIDES:
		s.path([top + Vector3(0.060 * side, 0.010, 0.0), top + Vector3(0.200 * side, 0.080, -0.01), top + Vector3(0.250 * side, 0.250, -0.03), top + Vector3(0.190 * side, 0.420, -0.04)], [0.034, 0.034, 0.024, 0.005])
	s.hoop(top + Vector3(0.0, 0.200, -0.015), Vector2(0.125, 0.125), 0.021, Vector3(78.0, 0.0, 0.0))
	s.paint(Surface.STONE, SUN, 0.2)
	s.egg(top + Vector3(0.0, 0.200, -0.015), Vector3(0.112, 0.112, 0.034), Vector3(-12.0, 0.0, 0.0))
	s.refine(1.0)


func _add_hand(s: Sculpture, wrist: Vector3, way: Vector3, curl: Vector3) -> void:
	s.paint(Surface.SKIN, FLESH, 0.8)
	s.melt(0.006)
	s.limb(wrist, wrist + way * 0.075, 0.034, 0.042)
	for finger in 4:
		var across := way.cross(Vector3.UP).normalized() * 0.026 * (finger - 1.5)
		var root := wrist + way * 0.090 + across
		s.path([root, root + way * 0.080 + across * 0.7, root + way * 0.120 + across + curl], [0.016, 0.014, 0.004])
	s.melt(0.0)


func _add_staff_arm(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	var shoulder := Vector3(0.265, 1.400, 0.0)
	var elbow := Vector3(0.400, 1.140, 0.050)
	var hand := Vector3(0.430, 1.130, 0.330)
	_add_wrapped_arm(s, shoulder, elbow, hand)
	s.paint(Surface.SKIN, FLESH, 0.8)
	s.egg(hand, Vector3(0.048, 0.050, 0.048))
	var foot := hand + Vector3(-0.010, -1.060, 0.050)
	var head := hand + Vector3(0.020, 0.900, -0.020)
	s.paint(Surface.METAL, OLD_GOLD)
	s.limb(foot, head, 0.022, 0.024)
	s.paint(Surface.METAL, GOLD)
	for ring in 3:
		s.hoop(hand.lerp(head, 0.30 + 0.30 * ring), Vector2(0.032, 0.032), 0.014)
	s.path([head, head + Vector3(0.0, 0.190, -0.040), head + Vector3(0.0, 0.290, 0.080), head + Vector3(0.0, 0.230, 0.220), head + Vector3(0.0, 0.110, 0.240)], [0.030, 0.034, 0.034, 0.028, 0.008])
	s.paint(Surface.GLOW, SOUL)
	s.egg(head + Vector3(0.0, 0.135, 0.090), Vector3(0.042, 0.056, 0.042))
	s.stop_moving()


func _add_wrapped_arm(s: Sculpture, shoulder: Vector3, elbow: Vector3, wrist: Vector3) -> void:
	var side := signf(elbow.x)
	s.strike_with_arm(side)
	s.paint(Surface.SKIN, FLESH, 0.9)
	s.melt(0.012)
	s.limb(shoulder, elbow, 0.060, 0.046)
	s.strike_with_forearm(side)
	s.limb(elbow, wrist, 0.046, 0.036)
	s.strike_with_arm(side)
	s.melt(0.0)
	s.paint(Surface.CLOTH, LINEN, 1.5)
	s.limb(shoulder.lerp(elbow, 0.30), shoulder.lerp(elbow, 0.62), 0.066, 0.060)
	s.strike_with_forearm(side)
	s.paint(Surface.METAL, GOLD)
	s.limb(elbow.lerp(wrist, 0.35), elbow.lerp(wrist, 0.82), 0.060, 0.054)
	s.paint(Surface.CLOTH, OLD_LINEN, 1.6)
	s.path([elbow, elbow + Vector3(0.05 * signf(elbow.x), -0.22, -0.03), elbow + Vector3(0.10 * signf(elbow.x), -0.46, -0.10)], [0.052, 0.050, 0.010], 0.4, Vector3(signf(elbow.x), 0.0, 0.0))


func _add_casting_arm(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, ARM_SWING)
	var shoulder := Vector3(-0.265, 1.400, 0.0)
	var elbow := Vector3(-0.440, 1.210, 0.090)
	var wrist := Vector3(-0.480, 1.440, 0.290)
	_add_wrapped_arm(s, shoulder, elbow, wrist)
	_add_hand(s, wrist, Vector3(-0.08, 0.50, 0.86).normalized(), Vector3(0.0, 0.055, -0.020))
	s.stop_moving()


func _add_wing(s: Sculpture, side: float) -> void:
	s.flap_from(WING_HEIGHT, WING_FLAP)
	s.strike_with_wing(side)
	var root := Vector3(0.100 * side, 1.300, -0.200)
	var bow: Array[Vector3] = [root, root + Vector3(0.260 * side, 0.330, -0.060), root + Vector3(0.560 * side, 0.560, -0.090), root + Vector3(0.800 * side, 0.600, -0.100)]
	for feather in FEATHERS:
		if feather + (FEATHERS if side > 0.0 else 0) in LOST_FEATHERS:
			continue
		var share := feather / float(FEATHERS - 1)
		var step := (1.0 - share) * 2.99
		var from := bow[int(step)].lerp(bow[int(step) + 1], fposmod(step, 1.0))
		var angle := lerpf(0.62, -1.15, share)
		var tall := lerpf(0.72, 0.52, share)
		var way := Vector3(cos(angle) * side, sin(angle), -0.16).normalized()
		s.paint(Surface.METAL, GOLD if feather % 2 == 0 else OLD_GOLD)
		s.limb(from, from + way * tall, 0.074, 0.052, 0.26)
		s.paint(Surface.LEATHER, LAPIS)
		s.limb(from + way * tall * 0.52 + Vector3(0.0, 0.0, 0.014), from + way * tall * 1.08, 0.070, 0.026, 0.30)
	s.paint(Surface.METAL, GOLD)
	s.path(bow, [0.050, 0.056, 0.046, 0.018])
	s.stop_moving()


func get_strikes() -> Dictionary:
	return {
		"size": SIZE,
		"bends_between": Vector2(0.94, 1.22),
		"joints": {
			"arms": Vector3(0.265, 1.400, 0.0), "left_forearm": Vector3(0.400, 1.140, 0.050), "right_forearm": Vector3(0.440, 1.210, 0.090),
			"wings": Vector3(0.10, 1.30, -0.20)
		},
		"blow": {
			"wind_up": {"left_arm": Vector3(-95.0, 0.0, 12.0), "left_forearm": Vector3(68.0, 0.0, 0.0), "right_arm": Vector3(-45.0, 0.0, 40.0), "wings": Vector3(0.0, 8.0, 20.0), "body": Vector4(-12.0, 0.0, 0.03, -0.05)},
			"strike": {"left_arm": Vector3(-26.0, 0.0, 0.0), "left_forearm": Vector3(8.0, 0.0, 0.0), "right_arm": Vector3(-20.0, 0.0, 0.0), "wings": Vector3(0.0, -18.0, -16.0), "body": Vector4(20.0, 0.0, -0.05, 0.10)},
		},
		"charge": {
			"wind_up": {"left_arm": Vector3(20.0, 0.0, 12.0), "right_arm": Vector3(40.0, 0.0, 20.0), "wings": Vector3(0.0, 30.0, 0.0), "body": Vector4(-20.0, 0.0, 0.0, -0.14)},
			"strike": {"left_arm": Vector3(-50.0, 0.0, 0.0), "left_forearm": Vector3(24.0, 0.0, 0.0), "right_arm": Vector3(-20.0, 0.0, 0.0), "wings": Vector3(0.0, 40.0, -10.0), "body": Vector4(28.0, 0.0, -0.04, 0.16)},
		},
		"cast": {
			"wind_up": {"left_arm": Vector3(-20.0, 0.0, 34.0), "left_forearm": Vector3(8.0, 0.0, -20.0), "right_arm": Vector3(-20.0, 0.0, 88.0), "wings": Vector3(0.0, 14.0, 24.0), "body": Vector4(-12.0, 0.0, 0.04, -0.02)},
			"strike": {"left_arm": Vector3(-34.0, 0.0, 0.0), "left_forearm": Vector3(20.0, 0.0, 0.0), "right_arm": Vector3(-34.0, 10.0, -6.0), "right_forearm": Vector3(24.0, 0.0, 0.0), "wings": Vector3(0.0, -26.0, 0.0), "body": Vector4(14.0, 0.0, -0.03, 0.08)},
		},
	}
