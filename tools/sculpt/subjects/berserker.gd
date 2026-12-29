extends "res://tools/sculpt/parts/hero_recipe.gd"

const SKIN := Color(0.72, 0.47, 0.34)
const FUR := Color(0.40, 0.28, 0.18)
const DARK_FUR := Color(0.24, 0.17, 0.12)
const BEARD := Color(0.74, 0.32, 0.08)
const PAINT := Color(0.62, 0.07, 0.05)
const TROUSERS := Color(0.28, 0.21, 0.16)
const HORN := Color(0.84, 0.77, 0.62)
const EYE := Color(1.0, 0.42, 0.22)


func build(sculpture: Sculpture) -> void:
	start(sculpture, 1800, 330)
	leg_swing = 0.65
	arm_swing = 0.42
	for side in SIDES:
		add_booted_leg(side, TROUSERS, LEATHER, 1.14)
		_add_fur_cuff(side)
	_s.bob_with_steps()
	_add_torso()
	_add_head()
	add_headwear(_add_helmet)
	for side in SIDES:
		_add_arm(side)
		_add_axe(side)


func _add_fur_cuff(side: float) -> void:
	_s.swing_from(HIP_HEIGHT, leg_swing * side)
	_s.bend_from(KNEE_HEIGHT, knee_bend * side)
	_s.paint(Surface.FUR, FUR)
	_s.hoop(Vector3(0.14 * side, 0.41, 0.0), Vector2(0.088, 0.088), 0.040)
	_s.stop_moving()


func _add_torso() -> void:
	_s.drape_from(HIP_HEIGHT, leg_swing * 0.8)
	_s.paint(Surface.FUR, FUR)
	_s.skirt(Vector3(0.0, 0.66, 0.0), Vector3(0.0, 1.0, 0.0), 0.255, 0.185, 0.85, Vector2(8.0, 0.04))
	_s.stop_moving()
	_s.paint(Surface.SKIN, SKIN, 0.4)
	_s.melt(0.045)
	_s.egg(Vector3(0.0, 1.10, 0.01), Vector3(0.175, 0.15, 0.13))
	_s.egg(Vector3(0.0, 1.31, -0.01), Vector3(0.240, 0.17, 0.155))
	_s.melt(0.025)
	for side in SIDES:
		_s.egg(Vector3(0.095 * side, 1.335, 0.105), Vector3(0.108, 0.078, 0.062), Vector3(0.0, 14.0 * side, 0.0))
		for row in 2:
			_s.egg(Vector3(0.042 * side, 1.21 - 0.085 * row, 0.122), Vector3(0.044, 0.042, 0.032))
	_s.melt(0.0)
	_s.paint(Surface.SKIN, PAINT)
	_s.path([Vector3(0.19, 1.44, 0.10), Vector3(0.10, 1.35, 0.165), Vector3(0.055, 1.23, 0.152)], [0.016, 0.018, 0.010], 0.6)
	add_belt(Vector2(0.185, 0.150), STEEL)
	_s.paint(Surface.LEATHER, LEATHER)
	_s.limb(Vector3(-0.21, 1.42, 0.07), Vector3(0.14, 1.03, 0.135), 0.024, 0.024)
	_s.drape_from(HIP_HEIGHT, 0.15)
	_s.paint(Surface.FUR, DARK_FUR)
	_s.skirt(Vector3(0.0, 0.60, -0.25), Vector3(0.0, 1.45, -0.11), 0.27, 0.23, 0.36, Vector2(7.0, 0.04))
	_s.stop_moving()
	_s.paint(Surface.FUR, FUR)
	_s.melt(0.04)
	for side in SIDES:
		_s.egg(Vector3(0.21 * side, 1.47, -0.03), Vector3(0.150, 0.090, 0.145), Vector3(0.0, 0.0, -20.0 * side))
	_s.egg(Vector3(0.0, 1.49, -0.10), Vector3(0.17, 0.085, 0.10))
	_s.melt(0.0)


func _add_head() -> void:
	_s.place(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.08), Vector3(0.0, -0.10, 0.02)))
	add_face(SKIN, EYE)
	_s.refine(1.4)
	_s.paint(Surface.SKIN, PAINT)
	for side in SIDES:
		_s.egg(Vector3(0.047 * side, 1.645, 0.098), Vector3(0.024, 0.036, 0.014), Vector3(0.0, 24.0 * side, 0.0))
	_s.paint(Surface.FUR, BEARD)
	_s.melt(0.025)
	_s.path(
		[Vector3(0.0, 1.565, 0.075), Vector3(0.0, 1.48, 0.13), Vector3(0.0, 1.36, 0.155), Vector3(0.0, 1.23, 0.15)],
		[0.090, 0.108, 0.080, 0.018], 0.66
	)
	for side in SIDES:
		_s.limb(Vector3(0.010 * side, 1.602, 0.138), Vector3(0.088 * side, 1.545, 0.118), 0.024, 0.014)
		_s.limb(Vector3(0.086 * side, 1.68, 0.02), Vector3(0.080 * side, 1.54, 0.06), 0.028, 0.050)
	_s.egg(Vector3(0.0, 1.70, -0.03), Vector3(0.100, 0.100, 0.105))
	_s.limb(Vector3(0.0, 1.66, -0.08), Vector3(0.0, 1.46, -0.12), 0.085, 0.06)
	_s.melt(0.0)
	_s.reset_place()
	_s.refine(1.0)


func _add_helmet() -> void:
	_s.refine(1.3)
	_s.paint(Surface.METAL, STEEL)
	_s.melt(0.012)
	_s.egg(Vector3(0.0, 1.755, 0.015), Vector3(0.142, 0.135, 0.150))
	_s.limb(Vector3(0.0, 1.765, 0.168), Vector3(0.0, 1.66, 0.182), 0.018, 0.016)
	_s.melt(0.0)
	_s.paint(Surface.VOID, SOCKET)
	_s.carve(func() -> void:
		_s.block(Vector3(0.0, 1.62, 0.02), Vector3(0.4, 0.20, 0.4))
	)
	_s.paint(Surface.METAL, STEEL.darkened(0.3))
	_s.hoop(Vector3(0.0, 1.735, 0.015), Vector2(0.142, 0.150), 0.020)
	_s.limb(Vector3(0.0, 1.89, -0.02), Vector3(0.0, 1.75, 0.165), 0.018, 0.018)
	_s.limb(Vector3(0.0, 1.76, 0.170), Vector3(0.0, 1.665, 0.186), 0.018, 0.015)
	_s.paint(Surface.BONE, HORN)
	_s.melt(0.01)
	for side in SIDES:
		_s.path(
			[Vector3(0.13 * side, 1.79, 0.01), Vector3(0.235 * side, 1.81, 0.015), Vector3(0.300 * side, 1.90, 0.03), Vector3(0.300 * side, 2.04, 0.05)],
			[0.050, 0.042, 0.030, 0.007]
		)
	_s.melt(0.0)
	_s.refine(1.0)


func _add_arm(side: float) -> void:
	_s.swing_from(SHOULDER_HEIGHT, -arm_swing * side)
	var elbow := Vector3(0.355 * side, 1.15, -0.04)
	var wrist := Vector3(0.345 * side, 1.03, 0.14)
	_s.paint(Surface.SKIN, SKIN, 0.4)
	_s.melt(0.025)
	_s.egg(Vector3(0.265 * side, 1.38, 0.0), Vector3(0.092, 0.092, 0.092))
	_s.limb(Vector3(0.275 * side, 1.38, 0.0), elbow, 0.082, 0.064)
	_s.egg(Vector3(0.325 * side, 1.27, 0.012), Vector3(0.076, 0.086, 0.078))
	_s.limb(elbow, wrist, 0.070, 0.048)
	_s.melt(0.0)
	_s.paint(Surface.LEATHER, LEATHER)
	_s.limb(elbow.lerp(wrist, 0.45), wrist, 0.067, 0.056)
	add_hand(side, wrist, SKIN)
	_s.stop_moving()


func _add_axe(side: float) -> void:
	hold(Vector3(0.22 * side, 0.70, 0.68), side)
	_s.paint(Surface.BARK, Color(0.38, 0.25, 0.15), 0.4)
	_s.limb(Vector3(0.0, -0.17, 0.0), Vector3(0.0, 0.58, 0.0), 0.022, 0.024)
	_s.paint(Surface.METAL, STEEL.darkened(0.25))
	_s.block(Vector3(0.0, 0.47, 0.0), Vector3(0.065, 0.13, 0.065))
	_s.block(Vector3(0.0, 0.47, 0.10), Vector3(0.034, 0.16, 0.12), Vector3(90.0, 0.0, 0.0), 1.9, 0.006)
	_s.paint(Surface.METAL, Color(0.84, 0.87, 0.92))
	_s.path([Vector3(0.0, 0.655, 0.145), Vector3(0.0, 0.54, 0.195), Vector3(0.0, 0.40, 0.195), Vector3(0.0, 0.27, 0.135)], [0.008, 0.040, 0.040, 0.008], 0.5, Vector3.RIGHT)
	_s.limb(Vector3(0.0, 0.47, -0.02), Vector3(0.0, 0.48, -0.14), 0.030, 0.005)
	let_go()
