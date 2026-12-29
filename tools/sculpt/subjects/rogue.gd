extends "res://tools/sculpt/parts/hero_recipe.gd"

const CLOAK := Color(0.12, 0.36, 0.22)
const DARK_CLOAK := Color(0.07, 0.23, 0.15)
const TROUSERS := Color(0.20, 0.17, 0.15)
const SKIN := Color(0.76, 0.54, 0.41)
const MASK := Color(0.10, 0.10, 0.11)
const HAIR := Color(0.62, 0.27, 0.10)
const EYE := Color(0.42, 0.85, 0.60)
const HOLLOW := Color(0.02, 0.035, 0.03)


func build(sculpture: Sculpture) -> void:
	start(sculpture)
	leg_swing = 0.72
	arm_swing = 0.5
	for side in SIDES:
		add_booted_leg(side, TROUSERS)
	_s.bob_with_steps()
	_add_tunic()
	add_cape(CLOAK, 0.42, 0.33)
	_add_hood()
	for side in SIDES:
		_add_arm(side)
		_add_dagger(side)


func _add_tunic() -> void:
	_s.drape_from(HIP_HEIGHT, leg_swing * 0.8)
	_s.paint(Surface.CLOTH, DARK_CLOAK)
	_s.skirt(Vector3(0.0, 0.64, 0.0), Vector3(0.0, 1.0, 0.0), 0.225, 0.145, 0.85, Vector2(7.0, 0.035))
	_s.stop_moving()
	_s.paint(Surface.LEATHER, LEATHER.lightened(0.05))
	_s.melt(0.03)
	_s.egg(Vector3(0.0, 1.20, 0.0), Vector3(0.172, 0.26, 0.135))
	_s.melt(0.0)
	add_belt(Vector2(0.158, 0.132), BRASS)
	_s.paint(Surface.LEATHER, LEATHER.darkened(0.25))
	for side in SIDES:
		_s.limb(Vector3(0.15 * side, 1.36, 0.075), Vector3(-0.13 * side, 1.03, 0.115), 0.019, 0.019)
		_s.block(Vector3(0.15 * side, 0.91, 0.08), Vector3(0.08, 0.11, 0.06), Vector3(0.0, 45.0 * side, 0.0), 0.85)


func _add_hood() -> void:
	_s.refine(1.4)
	_s.paint(Surface.CLOTH, CLOAK)
	_s.melt(0.04)
	_s.egg(Vector3(0.0, 1.665, -0.005), Vector3(0.150, 0.170, 0.160))
	_s.limb(Vector3(0.0, 1.76, -0.05), Vector3(0.0, 1.74, -0.22), 0.09, 0.022)
	_s.skirt(Vector3(0.0, 1.27, 0.0), Vector3(0.0, 1.56, 0.0), 0.245, 0.115, 0.80, Vector2(6.0, 0.028))
	_s.melt(0.01)
	_s.paint(Surface.VOID, HOLLOW)
	_s.carve(func() -> void:
		_s.egg(Vector3(0.0, 1.645, 0.145), Vector3(0.094, 0.118, 0.120))
	)
	_s.melt(0.0)
	add_face(SKIN, EYE, true)
	_s.refine(1.4)
	_s.paint(Surface.CLOTH, MASK)
	_s.melt(0.015)
	_s.egg(Vector3(0.0, 1.575, 0.070), Vector3(0.080, 0.062, 0.083))
	_s.limb(Vector3(0.0, 1.632, 0.105), Vector3(0.0, 1.59, 0.150), 0.026, 0.018)
	_s.paint(Surface.FUR, HAIR)
	_s.path([Vector3(-0.03, 1.755, 0.10), Vector3(0.035, 1.735, 0.118), Vector3(0.082, 1.665, 0.100)], [0.020, 0.026, 0.014])
	_s.path([Vector3(0.080, 1.60, 0.10), Vector3(0.095, 1.46, 0.15), Vector3(0.085, 1.30, 0.165)], [0.024, 0.029, 0.010])
	_s.melt(0.0)
	_s.refine(1.0)


func _add_arm(side: float) -> void:
	_s.swing_from(SHOULDER_HEIGHT, -arm_swing * side)
	var elbow := Vector3(0.30 * side, 1.13, -0.04)
	var wrist := Vector3(0.325 * side, 1.03, 0.15)
	_s.paint(Surface.CLOTH, DARK_CLOAK)
	_s.limb(Vector3(0.20 * side, 1.39, 0.0), elbow, 0.066, 0.054)
	_s.limb(elbow, wrist, 0.052, 0.042)
	_s.paint(Surface.LEATHER, LEATHER)
	_s.limb(elbow.lerp(wrist, 0.25), wrist, 0.057, 0.048)
	_s.egg(Vector3(0.215 * side, 1.40, 0.0), Vector3(0.088, 0.066, 0.095), Vector3(0.0, 0.0, -28.0 * side))
	add_hand(side, wrist, LEATHER, Surface.LEATHER)
	_s.stop_moving()


func _add_dagger(side: float) -> void:
	hold(Vector3(0.12 * side, 0.52, 0.85), side)
	_s.paint(Surface.LEATHER, LEATHER)
	_s.limb(Vector3(0.0, -0.09, 0.0), Vector3(0.0, 0.07, 0.0), 0.018, 0.020)
	_s.paint(Surface.METAL, BRASS)
	_s.egg(Vector3(0.0, -0.105, 0.0), Vector3.ONE * 0.027)
	_s.path([Vector3(-0.085, 0.10, 0.0), Vector3(0.0, 0.075, 0.0), Vector3(0.085, 0.10, 0.0)], [0.014, 0.021, 0.014])
	_s.paint(Surface.METAL, Color(0.82, 0.85, 0.90))
	_s.blade(Vector3(0.0, 0.08, 0.0), Vector3(0.0, 0.52, 0.0), 0.080, 0.032, Vector3.BACK, 0.6)
	let_go()
