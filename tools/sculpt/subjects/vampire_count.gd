extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const COAT := Color(0.13, 0.11, 0.14)
const LINING := Color(0.46, 0.04, 0.05)
const VEST := Color(0.34, 0.05, 0.07)
const SILVER := Color(0.62, 0.60, 0.62)
const GOLD := Color(0.70, 0.49, 0.20)
const SKIN := Color(0.56, 0.52, 0.53)
const HAIR := Color(0.36, 0.35, 0.39)
const CLAW := Color(0.18, 0.14, 0.15)
const HOLLOW := Color(0.07, 0.02, 0.03)
const BLOOD := Color(1.0, 0.13, 0.10)
const FANG := Color(0.92, 0.88, 0.78)
const SIZE := 1.62
const HIP_HEIGHT := 0.94
const KNEE_HEIGHT := 0.5
const SHOULDER_HEIGHT := 1.44
const LEG_SWING := 0.42
const ARM_SWING := 0.26


func build(s: Sculpture) -> void:
	s.cell = 0.0205
	s.triangles = 3300
	s.texture_size = 512
	s.scale_everything(SIZE)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_coat(s)
	_add_cape(s)
	_add_collar(s)
	_add_head(s)
	for side in SIDES:
		_add_arm(s, side)


func get_look() -> Dictionary:
	return {"brightness": 1.65, "rim_strength": 1.0, "rim_color": Color(0.80, 0.56, 0.62)}


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.paint(Surface.CLOTH, COAT)
	s.limb(Vector3(0.09 * side, 0.94, 0.0), Vector3(0.12 * side, 0.52, 0.03), 0.095, 0.070)
	s.bend_from(KNEE_HEIGHT, 0.55 * side)
	s.paint(Surface.LEATHER, COAT.lightened(0.05))
	s.limb(Vector3(0.12 * side, 0.54, 0.02), Vector3(0.125 * side, 0.10, -0.02), 0.080, 0.055)
	s.limb(Vector3(0.125 * side, 0.055, -0.05), Vector3(0.15 * side, 0.035, 0.20), 0.056, 0.022)
	s.paint(Surface.METAL, SILVER)
	s.hoop(Vector3(0.12 * side, 0.50, 0.02), Vector2(0.082, 0.082), 0.014)
	s.hoop(Vector3(0.125 * side, 0.13, -0.02), Vector2(0.060, 0.060), 0.010)
	s.stop_moving()


func _add_coat(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.26)
	s.paint(Surface.CLOTH, COAT)
	s.skirt(Vector3(0.0, 0.52, -0.03), Vector3(0.0, 1.05, 0.0), 0.245, 0.155, 0.80, Vector2(7.0, 0.035))
	s.stop_moving()
	s.melt(0.03)
	s.egg(Vector3(0.0, 1.28, 0.0), Vector3(0.200, 0.235, 0.140))
	s.egg(Vector3(0.0, 1.10, 0.0), Vector3(0.155, 0.140, 0.125))
	s.melt(0.0)
	s.paint(Surface.LEATHER, VEST)
	s.block(Vector3(0.0, 1.22, 0.112), Vector3(0.150, 0.34, 0.060), Vector3(-3.0, 0.0, 0.0), 1.35, 0.02)
	s.paint(Surface.METAL, GOLD)
	for button in 4:
		for side in SIDES:
			s.egg(Vector3(0.045 * side, 1.09 + 0.075 * button, 0.147), Vector3(0.013, 0.013, 0.010))
	for side in SIDES:
		s.limb(Vector3(0.085 * side, 1.04, 0.118), Vector3(0.135 * side, 1.42, 0.105), 0.013, 0.013)
	s.hoop(Vector3(0.0, 1.03, 0.0), Vector2(0.160, 0.134), 0.020)
	s.paint(Surface.CLOTH, FANG)
	s.path([Vector3(0.0, 1.47, 0.115), Vector3(0.0, 1.40, 0.165), Vector3(0.0, 1.31, 0.160)], [0.040, 0.052, 0.018], 0.55)
	s.paint(Surface.METAL, GOLD)
	s.egg(Vector3(0.0, 1.435, 0.180), Vector3(0.034, 0.040, 0.016))
	s.paint(Surface.GLOW, BLOOD)
	s.egg(Vector3(0.0, 1.435, 0.194), Vector3(0.020, 0.026, 0.012))


func _add_cape(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.22)
	s.paint(Surface.CLOTH, LINING, 1.2)
	s.melt(0.0)
	for side in SIDES:
		s.limb(Vector3(0.20 * side, 1.44, -0.08), Vector3(0.52 * side, 0.24, -0.17), 0.10, 0.215, 0.16, Vector3(0.35 * side, 0.0, 1.0))
	s.skirt(Vector3(0.0, 0.10, -0.29), Vector3(0.0, 1.46, -0.10), 0.52, 0.20, 0.25, Vector2(9.0, 0.06))
	s.paint(Surface.CLOTH, COAT.darkened(0.2), 1.7)
	s.skirt(Vector3(0.0, 0.07, -0.34), Vector3(0.0, 1.48, -0.125), 0.60, 0.22, 0.25, Vector2(9.0, 0.06))
	for point in 7:
		var place := (point - 3) / 3.0
		s.limb(Vector3(0.52 * place, 0.20, -0.44 + 0.12 * absf(place)), Vector3(0.58 * place, 0.02, -0.48 + 0.12 * absf(place)), 0.085, 0.008, 0.35)
	s.stop_moving()


func _add_collar(s: Sculpture) -> void:
	for side in SIDES:
		var root := Vector3(0.135 * side, 1.46, -0.035)
		var tip := Vector3(0.285 * side, 1.86, -0.075)
		s.paint(Surface.CLOTH, COAT.darkened(0.2))
		s.limb(root + Vector3(0.0, 0.0, -0.022), tip + Vector3(0.0, 0.0, -0.022), 0.120, 0.030, 0.20, Vector3(-0.75 * side, 0.0, 0.65))
		s.paint(Surface.CLOTH, LINING)
		s.limb(root, tip + Vector3(-0.012 * side, -0.015, 0.0), 0.108, 0.022, 0.20, Vector3(-0.75 * side, 0.0, 0.65))
		s.paint(Surface.METAL, GOLD)
		s.egg(Vector3(0.155 * side, 1.45, 0.085), Vector3(0.036, 0.036, 0.022))
	s.paint(Surface.CLOTH, COAT.darkened(0.2))
	s.limb(Vector3(0.0, 1.47, -0.13), Vector3(0.0, 1.70, -0.175), 0.145, 0.120, 0.22)
	s.paint(Surface.METAL, GOLD)
	s.path([Vector3(-0.155, 1.43, 0.09), Vector3(0.0, 1.375, 0.155), Vector3(0.155, 1.43, 0.09)], [0.009, 0.009, 0.009])


func _add_head(s: Sculpture) -> void:
	s.refine(1.7)
	s.paint(Surface.SKIN, SKIN, 0.12)
	s.melt(0.018)
	s.limb(Vector3(0.0, 1.45, 0.0), Vector3(0.0, 1.55, 0.02), 0.052, 0.052)
	s.egg(Vector3(0.0, 1.675, 0.035), Vector3(0.086, 0.122, 0.108))
	s.egg(Vector3(0.0, 1.580, 0.078), Vector3(0.045, 0.052, 0.056))
	s.path([Vector3(0.0, 1.700, 0.135), Vector3(0.0, 1.655, 0.170), Vector3(0.0, 1.635, 0.158)], [0.014, 0.018, 0.010])
	s.melt(0.010)
	for side in SIDES:
		s.limb(Vector3(0.012 * side, 1.700, 0.142), Vector3(0.074 * side, 1.728, 0.108), 0.015, 0.009)
		s.egg(Vector3(0.060 * side, 1.632, 0.092), Vector3(0.022, 0.018, 0.028))
		s.limb(Vector3(0.082 * side, 1.665, 0.02), Vector3(0.150 * side, 1.760, -0.035), 0.026, 0.004, 0.5)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.036 * side, 1.680, 0.142), Vector3(0.024, 0.014, 0.024), Vector3(0.0, 0.0, 14.0 * side))
		s.egg(Vector3(0.0, 1.588, 0.138), Vector3(0.032, 0.013, 0.026))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, BLOOD)
	for side in SIDES:
		s.egg(Vector3(0.036 * side, 1.679, 0.127), Vector3(0.014, 0.008, 0.010))
	s.paint(Surface.BONE, FANG)
	for side in SIDES:
		s.limb(Vector3(0.018 * side, 1.592, 0.134), Vector3(0.018 * side, 1.556, 0.140), 0.007, 0.002)
	s.paint(Surface.FUR, HAIR)
	s.melt(0.015)
	s.egg(Vector3(0.0, 1.735, -0.015), Vector3(0.096, 0.088, 0.104))
	s.limb(Vector3(0.0, 1.775, 0.085), Vector3(0.0, 1.750, 0.125), 0.036, 0.008)
	s.path([Vector3(0.0, 1.72, -0.07), Vector3(0.0, 1.55, -0.115), Vector3(0.0, 1.36, -0.13)], [0.090, 0.080, 0.020], 0.55)
	s.melt(0.0)
	s.refine(1.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	s.strike_with_arm(side)
	var elbow := Vector3(0.330 * side, 1.16, 0.02)
	var wrist := Vector3(0.345 * side, 1.15, 0.27)
	s.paint(Surface.CLOTH, COAT.lightened(0.03))
	s.melt(0.015)
	s.egg(Vector3(0.215 * side, 1.425, 0.0), Vector3(0.092, 0.080, 0.090))
	s.limb(Vector3(0.225 * side, 1.41, 0.0), elbow, 0.074, 0.060)
	s.strike_with_forearm(side)
	s.limb(elbow, wrist, 0.060, 0.062)
	s.melt(0.0)
	s.paint(Surface.LEATHER, LINING)
	s.limb(wrist - Vector3(0.0, 0.0, 0.055), wrist + Vector3(0.0, 0.0, 0.010), 0.070, 0.076)
	s.paint(Surface.METAL, GOLD)
	s.hoop(wrist + Vector3(0.0, 0.0, 0.012), Vector2(0.074, 0.074), 0.011, Vector3(90.0, 0.0, 0.0))
	s.paint(Surface.SKIN, SKIN, 0.4)
	s.melt(0.008)
	var palm := wrist + Vector3(0.0, 0.0, 0.075)
	s.egg(palm, Vector3(0.042, 0.032, 0.052))
	for finger in 4:
		var spread := 0.027 * (finger - 1.5)
		var knuckle := palm + Vector3(spread, 0.012, 0.035)
		var bend := knuckle + Vector3(spread * 0.7, 0.026, 0.070)
		s.paint(Surface.SKIN, SKIN, 0.4)
		s.limb(knuckle, bend, 0.014, 0.012)
		s.paint(Surface.BONE, CLAW)
		s.limb(bend, bend + Vector3(spread * 0.3, -0.050, 0.075), 0.012, 0.003)
	s.melt(0.0)
	s.stop_moving()


func get_strikes() -> Dictionary:
	return {
		"size": SIZE,
		"bends_between": Vector2(0.96, 1.28),
		"joints": {"arms": Vector3(0.215, 1.42, 0.0), "forearms": Vector3(0.330, 1.16, 0.02)},
		"blow": {
			"wind_up": {"arms": Vector3(-125.0, 0.0, 18.0), "forearms": Vector3(-30.0, 0.0, 0.0), "body": Vector4(-14.0, 0.0, 0.03, -0.06)},
			"strike": {"arms": Vector3(-28.0, 0.0, -8.0), "forearms": Vector3(42.0, 0.0, 0.0), "body": Vector4(32.0, 0.0, -0.09, 0.14)},
		},
		"charge": {
			"wind_up": {"arms": Vector3(48.0, 0.0, 34.0), "forearms": Vector3(-20.0, 0.0, 0.0), "body": Vector4(-20.0, 0.0, -0.05, -0.14)},
			"strike": {"arms": Vector3(-62.0, 0.0, 10.0), "forearms": Vector3(40.0, 0.0, 0.0), "body": Vector4(33.0, 0.0, -0.08, 0.18)},
		},
		"cast": {
			"wind_up": {"arms": Vector3(-10.0, 0.0, 92.0), "forearms": Vector3(-60.0, 0.0, 0.0), "body": Vector4(-13.0, 0.0, 0.03, -0.04)},
			"strike": {"arms": Vector3(-80.0, -10.0, 4.0), "forearms": Vector3(60.0, 0.0, 0.0), "body": Vector4(16.0, 0.0, -0.04, 0.08)},
		},
	}
