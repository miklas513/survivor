extends "res://tools/sculpt/parts/hero_recipe.gd"

const ROBE := Color(0.24, 0.35, 0.15)
const DARK_ROBE := Color(0.35, 0.25, 0.15)
const FUR := Color(0.50, 0.38, 0.24)
const HAIR := Color(0.56, 0.36, 0.18)
const SKIN := Color(0.80, 0.58, 0.44)
const ANTLER := Color(0.82, 0.73, 0.55)
const LEAF := Color(0.30, 0.52, 0.14)
const WOOD := Color(0.42, 0.30, 0.19)
const SPIRIT := Color(0.40, 0.95, 0.28)
const AMBER := Color(1.0, 0.66, 0.16)
const EYE := Color(0.52, 0.80, 0.40)


func build(sculpture: Sculpture) -> void:
	start(sculpture, 1850, 200)
	leg_swing = 0.5
	arm_swing = 0.32
	for side in SIDES:
		add_robe_shoe(side, WOOD)
	_s.bob_with_steps()
	add_robe(ROBE, DARK_ROBE, 0.32)
	_add_hem()
	add_belt(Vector2(0.168, 0.145), WOOD)
	add_cape(DARK_ROBE.darkened(0.2), 0.34, 0.32)
	_s.paint(Surface.FUR, FUR)
	_s.melt(0.04)
	for side in SIDES:
		_s.egg(Vector3(0.155 * side, 1.445, -0.01), Vector3(0.135, 0.075, 0.13), Vector3(0.0, 0.0, -22.0 * side))
	_s.egg(Vector3(0.0, 1.45, -0.08), Vector3(0.15, 0.08, 0.10))
	_s.melt(0.0)
	add_face(SKIN, EYE, true)
	add_hair(HAIR, 0.46)
	for side in SIDES:
		_add_antler(side)
		add_sleeved_arm(side, ROBE.darkened(0.12), FUR, SKIN, 1.0 if side < 0.0 else STAFF_SHARE)
	add_headwear(_add_circlet)
	_add_staff()


func _add_hem() -> void:
	_s.drape_from(HIP_HEIGHT, leg_swing * 0.85)
	_s.paint(Surface.MOSS, LEAF.darkened(0.25))
	for leaf in 9:
		var angle := TAU * leaf / 9.0
		var out := Vector3(cos(angle) * 0.31, 0.0, sin(angle) * 0.27 - 0.02)
		_s.limb(out + Vector3.UP * 0.30, out * 1.08 + Vector3.UP * 0.12, 0.062, 0.012, 0.4, Vector3(cos(angle), 0.0, sin(angle)))
	_s.stop_moving()


func _add_antler(side: float) -> void:
	_s.paint(Surface.BONE, ANTLER)
	_s.melt(0.008)
	_s.path(
		[Vector3(0.055 * side, 1.77, 0.0), Vector3(0.13 * side, 1.90, -0.02), Vector3(0.235 * side, 2.00, -0.01), Vector3(0.265 * side, 2.18, 0.03)],
		[0.026, 0.024, 0.020, 0.006]
	)
	_s.path([Vector3(0.14 * side, 1.91, -0.02), Vector3(0.125 * side, 2.05, 0.04)], [0.018, 0.006])
	_s.path([Vector3(0.235 * side, 2.0, -0.01), Vector3(0.345 * side, 2.06, 0.02)], [0.017, 0.006])
	_s.melt(0.0)


func _add_circlet() -> void:
	_s.paint(Surface.BARK, WOOD, 0.4)
	_s.hoop(Vector3(0.0, 1.735, 0.0), Vector2(0.105, 0.122), 0.014, Vector3(-8.0, 0.0, 0.0))
	_s.paint(Surface.MOSS, LEAF)
	for side in SIDES:
		for leaf in 3:
			var angle := (0.42 + 0.50 * leaf) * side
			var place := Vector3(sin(angle) * 0.112, 1.742 + 0.012 * leaf, cos(angle) * 0.128)
			_s.limb(place, place + Vector3(cos(angle) * 0.055 * side, 0.030, -sin(angle) * 0.055 * side), 0.028, 0.006, 0.45, Vector3(sin(angle), 0.0, cos(angle)))
	_s.paint(Surface.GLOW, AMBER)
	_s.egg(Vector3(0.0, 1.745, 0.130), Vector3(0.018, 0.026, 0.014))


func _add_staff() -> void:
	_s.swing_from(SHOULDER_HEIGHT, -arm_swing * STAFF_SHARE)
	_s.paint(Surface.BARK, WOOD, 0.7)
	_s.melt(0.012)
	_s.path(
		[Vector3(0.355, 0.04, 0.25), Vector3(0.325, 0.5, 0.26), Vector3(0.345, 1.0, 0.265), Vector3(0.325, 1.42, 0.27), Vector3(0.345, 1.68, 0.28)],
		[0.020, 0.026, 0.025, 0.030, 0.038]
	)
	for side in SIDES:
		_s.path(
			[Vector3(0.345, 1.66, 0.28), Vector3(0.345 + 0.11 * side, 1.76, 0.28), Vector3(0.345 + 0.125 * side, 1.90, 0.28), Vector3(0.345 + 0.045 * side, 2.03, 0.28)],
			[0.032, 0.026, 0.021, 0.008]
		)
	_s.melt(0.0)
	_s.paint(Surface.GLOW, SPIRIT)
	_s.egg(Vector3(0.345, 1.845, 0.28), Vector3(0.068, 0.076, 0.068))
	_s.paint(Surface.MOSS, LEAF)
	_s.limb(Vector3(0.44, 1.76, 0.29), Vector3(0.52, 1.72, 0.31), 0.034, 0.008, 0.4)
	_s.limb(Vector3(0.31, 1.45, 0.30), Vector3(0.24, 1.50, 0.33), 0.030, 0.008, 0.4)
	_s.stop_moving()
