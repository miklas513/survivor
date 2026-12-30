extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const BARK := Color(0.42, 0.32, 0.22)
const DARK_BARK := Color(0.28, 0.21, 0.15)
const MOSS := Color(0.25, 0.32, 0.11)
const ANTLER := Color(0.66, 0.57, 0.42)
const SKULL := Color(0.74, 0.66, 0.50)
const EMBER := Color(1.0, 0.48, 0.10)
const HOLLOW := Color(0.05, 0.03, 0.02)
const GOLD := Color(0.78, 0.56, 0.20)

const HIP_HEIGHT := 1.2
const KNEE_HEIGHT := 0.62
const SHOULDER_HEIGHT := 2.42
const LEG_SWING := 0.38
const KNEE_BEND := 0.4
const ARM_SWING := 0.28
const CROWN_THORNS := 9


func build(s: Sculpture) -> void:
	s.cell = 0.026
	s.triangles = 3300
	s.texture_size = 512
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_trunk(s)
	_add_mantle(s)
	_add_head(s)
	_add_crown(s)
	for side in SIDES:
		_add_antler(s, side)
		_add_arm(s, side)


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.paint(Surface.BARK, DARK_BARK, 1.6)
	s.melt(0.08)
	s.limb(Vector3(0.24 * side, 1.2, 0.0), Vector3(0.36 * side, 0.66, 0.08), 0.24, 0.17)
	s.limb(Vector3(0.12 * side, 1.15, 0.12), Vector3(0.31 * side, 0.62, 0.2), 0.08, 0.06)
	s.bend_from(KNEE_HEIGHT, KNEE_BEND * side)
	s.egg(Vector3(0.36 * side, 0.64, 0.1), Vector3(0.18, 0.17, 0.18))
	s.limb(Vector3(0.36 * side, 0.6, 0.06), Vector3(0.38 * side, 0.2, -0.02), 0.155, 0.17)
	for toe in 4:
		var angle := (-0.75 + 0.5 * toe) + 0.25 * side
		var way := Vector3(sin(angle), 0.0, cos(angle))
		var root := Vector3(0.38 * side, 0.17, 0.0)
		s.limb(root, root + way * 0.26 + Vector3(0.0, -0.07, 0.0), 0.11, 0.07)
		s.limb(root + way * 0.26 + Vector3(0.0, -0.07, 0.0), root + way * 0.48 + Vector3(0.0, -0.13, 0.0), 0.07, 0.036)
	s.limb(Vector3(0.38 * side, 0.15, -0.05), Vector3(0.42 * side, 0.05, -0.34), 0.10, 0.04)
	s.stop_moving()


func _add_trunk(s: Sculpture) -> void:
	s.paint(Surface.BARK, BARK, 1.8)
	s.melt(0.12)
	s.egg(Vector3(0.0, 1.32, 0.0), Vector3(0.40, 0.30, 0.30))
	s.limb(Vector3(0.0, 1.35, 0.0), Vector3(0.0, 1.95, 0.02), 0.30, 0.42)
	s.egg(Vector3(0.0, 2.15, -0.02), Vector3(0.66, 0.42, 0.40))
	s.paint(Surface.BARK, DARK_BARK, 1.6)
	s.melt(0.05)
	for side in SIDES:
		s.path([Vector3(0.12 * side, 1.18, 0.26), Vector3(0.34 * side, 1.55, 0.27), Vector3(0.30 * side, 1.95, 0.37), Vector3(0.46 * side, 2.3, 0.28)], [0.07, 0.075, 0.085, 0.07])
		s.path([Vector3(0.30 * side, 1.25, -0.15), Vector3(0.12 * side, 1.65, -0.31), Vector3(0.36 * side, 2.15, -0.36)], [0.07, 0.08, 0.06])
	s.melt(0.04)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.egg(Vector3(0.0, 1.78, 0.44), Vector3(0.17, 0.27, 0.20))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, EMBER)
	s.egg(Vector3(0.0, 1.74, 0.28), Vector3(0.115, 0.18, 0.08))
	s.paint(Surface.BARK, DARK_BARK)
	for bar in 3:
		s.limb(Vector3(-0.2, 1.60 + 0.14 * bar, 0.40), Vector3(0.2, 1.66 + 0.13 * bar, 0.41), 0.030, 0.026)


func _add_mantle(s: Sculpture) -> void:
	s.paint(Surface.MOSS, MOSS, 2.2)
	s.melt(0.07)
	for side in SIDES:
		s.egg(Vector3(0.56 * side, 2.50, -0.02), Vector3(0.33, 0.19, 0.33), Vector3(0.0, 0.0, -20.0 * side))
		s.limb(Vector3(0.62 * side, 2.44, 0.16), Vector3(0.68 * side, 2.12, 0.26), 0.12, 0.035)
		s.limb(Vector3(0.40 * side, 2.46, 0.24), Vector3(0.40 * side, 2.16, 0.37), 0.10, 0.03)
		s.limb(Vector3(0.45 * side, 2.44, -0.22), Vector3(0.42 * side, 1.80, -0.42), 0.17, 0.05)
	s.egg(Vector3(0.0, 2.50, -0.16), Vector3(0.40, 0.20, 0.28))
	s.limb(Vector3(0.0, 2.44, -0.26), Vector3(0.0, 1.45, -0.42), 0.22, 0.06)
	s.melt(0.0)


func _add_head(s: Sculpture) -> void:
	s.refine(1.35)
	s.paint(Surface.BONE, SKULL, 1.6)
	s.melt(0.06)
	s.egg(Vector3(0.0, 2.80, 0.22), Vector3(0.215, 0.215, 0.235))
	s.limb(Vector3(0.0, 2.74, 0.34), Vector3(0.0, 2.52, 0.60), 0.155, 0.085)
	s.limb(Vector3(0.0, 2.60, 0.30), Vector3(0.0, 2.44, 0.52), 0.09, 0.055)
	for side in SIDES:
		s.limb(Vector3(0.05 * side, 2.87, 0.42), Vector3(0.21 * side, 2.89, 0.28), 0.055, 0.045)
	s.melt(0.02)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.118 * side, 2.79, 0.42), Vector3(0.066, 0.056, 0.09))
			s.egg(Vector3(0.034 * side, 2.53, 0.68), Vector3(0.022, 0.04, 0.05))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, EMBER)
	for side in SIDES:
		s.egg(Vector3(0.115 * side, 2.79, 0.385), Vector3(0.044, 0.038, 0.035))
	s.paint(Surface.MOSS, MOSS.darkened(0.1), 1.6)
	s.melt(0.04)
	s.path([Vector3(0.0, 2.48, 0.36), Vector3(0.0, 2.28, 0.48), Vector3(0.02, 2.0, 0.50)], [0.13, 0.10, 0.03])
	s.melt(0.0)
	s.refine(1.0)


func _add_crown(s: Sculpture) -> void:
	s.paint(Surface.METAL, GOLD)
	s.hoop(Vector3(0.0, 2.97, 0.19), Vector2(0.205, 0.215), 0.034, Vector3(8.0, 0.0, 0.0))
	s.paint(Surface.BARK, DARK_BARK.lightened(0.1))
	for thorn in CROWN_THORNS:
		var angle := TAU * thorn / CROWN_THORNS
		var way := Vector3(sin(angle), 0.0, cos(angle))
		var root := Vector3(0.0, 2.98, 0.19) + way * 0.2
		s.limb(root, root + way * 0.075 + Vector3(0.0, 0.22 + 0.06 * (thorn % 2), 0.0), 0.040, 0.013)


func _add_antler(s: Sculpture, side: float) -> void:
	s.paint(Surface.BONE, ANTLER)
	s.melt(0.03)
	var points: Array[Vector3] = [
		Vector3(0.16 * side, 2.98, 0.10), Vector3(0.42 * side, 3.18, 0.0), Vector3(0.80 * side, 3.34, 0.02),
		Vector3(1.10 * side, 3.62, 0.08), Vector3(1.18 * side, 3.95, 0.14)
	]
	s.path(points, [0.075, 0.07, 0.06, 0.045, 0.016])
	s.path([Vector3(0.46 * side, 3.2, 0.0), Vector3(0.52 * side, 3.48, 0.08), Vector3(0.48 * side, 3.72, 0.12)], [0.055, 0.042, 0.014])
	s.path([Vector3(0.80 * side, 3.34, 0.02), Vector3(0.82 * side, 3.62, 0.06), Vector3(0.78 * side, 3.88, 0.1)], [0.052, 0.04, 0.014])
	s.limb(Vector3(1.08 * side, 3.6, 0.07), Vector3(1.32 * side, 3.76, 0.10), 0.036, 0.014)
	s.limb(Vector3(0.36 * side, 3.14, 0.02), Vector3(0.44 * side, 3.2, 0.32), 0.042, 0.014)
	s.paint(Surface.MOSS, MOSS)
	s.limb(Vector3(0.62 * side, 3.26, 0.01), Vector3(0.66 * side, 3.02, 0.02), 0.06, 0.018)
	s.limb(Vector3(0.94 * side, 3.45, 0.05), Vector3(0.96 * side, 3.22, 0.05), 0.05, 0.016)
	s.melt(0.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	s.strike_with_arm(side)
	var elbow := Vector3(0.96 * side, 1.72, -0.06)
	var wrist := Vector3(0.98 * side, 1.12, 0.26)
	s.paint(Surface.BARK, BARK, 1.7)
	s.melt(0.09)
	s.limb(Vector3(0.68 * side, 2.34, 0.0), elbow, 0.21, 0.145)
	s.egg(elbow, Vector3(0.18, 0.18, 0.18))
	s.strike_with_forearm(side)
	s.limb(elbow, wrist, 0.15, 0.19)
	s.strike_with_arm(side)
	s.paint(Surface.BARK, DARK_BARK, 1.5)
	s.melt(0.04)
	s.limb(Vector3(0.80 * side, 2.2, 0.14), wrist + Vector3(-0.06 * side, 0.1, 0.12), 0.06, 0.055)
	s.strike_with_forearm(side)
	s.limb(elbow, elbow + Vector3(0.16 * side, 0.22, -0.18), 0.08, 0.02)
	for claw in 4:
		var spread := (claw - 1.5) * 0.105
		var knuckle := wrist + Vector3(spread, -0.12, 0.05 + 0.03 * (claw % 2))
		var bend := knuckle + Vector3(spread * 0.5, -0.2, 0.12)
		s.path([knuckle, bend, bend + Vector3(-spread * 0.3, -0.2, -0.02)], [0.075, 0.056, 0.02])
	s.melt(0.0)
	s.stop_moving()


func get_strikes() -> Dictionary:
	return {
		"bends_between": Vector2(1.25, 1.85),
		"joints": {"arms": Vector3(0.62, 2.36, 0.0), "forearms": Vector3(0.96, 1.72, -0.06)},
		"blow": {
			"wind_up": {"arms": Vector3(-150.0, 0.0, 14.0), "forearms": Vector3(-20.0, 0.0, 0.0), "body": Vector4(-14.0, 0.0, 0.08, -0.10)},
			"strike": {"arms": Vector3(-42.0, 0.0, -8.0), "forearms": Vector3(16.0, 0.0, 0.0), "body": Vector4(32.0, 0.0, -0.20, 0.28)},
		},
		"charge": {
			"wind_up": {"arms": Vector3(38.0, 0.0, 30.0), "forearms": Vector3(-30.0, 0.0, 0.0), "body": Vector4(-18.0, 0.0, -0.10, -0.32)},
			"strike": {"arms": Vector3(55.0, 0.0, 20.0), "body": Vector4(34.0, 0.0, -0.18, 0.34)},
		},
		"cast": {
			"wind_up": {"arms": Vector3(-30.0, 0.0, 105.0), "forearms": Vector3(-25.0, 0.0, 20.0), "body": Vector4(-12.0, 0.0, 0.06, -0.06)},
			"strike": {"arms": Vector3(-80.0, 0.0, 12.0), "body": Vector4(18.0, 0.0, -0.10, 0.16)},
		},
	}
