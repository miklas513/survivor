extends "res://tools/sculpt/parts/hero_recipe.gd"

const DRESS := Color(0.20, 0.34, 0.60)
const DEEP_DRESS := Color(0.12, 0.19, 0.42)
const FUR := Color(0.82, 0.84, 0.88)
const HAIR := Color(0.80, 0.83, 0.90)
const SKIN := Color(0.80, 0.76, 0.86)
const SILVER := Color(0.74, 0.78, 0.86)
const ICE := Color(0.50, 0.84, 1.0)
const EYE := Color(0.40, 0.80, 1.0)


func build(sculpture: Sculpture) -> void:
	start(sculpture, 1850, 250)
	leg_swing = 0.46
	arm_swing = 0.32
	for side in SIDES:
		add_robe_shoe(side, SILVER.darkened(0.4))
	_s.bob_with_steps()
	add_robe(DRESS, DEEP_DRESS, 0.35, Vector2(10.0, 0.05))
	_s.drape_from(HIP_HEIGHT, leg_swing * 0.85)
	_s.paint(Surface.FUR, FUR)
	_s.hoop(Vector3(0.0, 0.13, -0.02), Vector2(0.345, 0.305), 0.052)
	_s.stop_moving()
	add_belt(Vector2(0.160, 0.138), SILVER)
	add_cape(DEEP_DRESS, 0.22, 0.36)
	_add_collar()
	add_face(SKIN, EYE, true)
	add_hair(HAIR, 0.52, 1.05)
	add_headwear(_add_crown)
	for side in SIDES:
		add_sleeved_arm(side, DRESS, FUR, SKIN, 1.0 if side < 0.0 else STAFF_SHARE)
	_add_staff()


func _add_collar() -> void:
	_s.paint(Surface.FUR, FUR)
	_s.melt(0.035)
	for side in SIDES:
		_s.egg(Vector3(0.15 * side, 1.45, -0.02), Vector3(0.130, 0.075, 0.125), Vector3(0.0, 0.0, -22.0 * side))
		_s.limb(Vector3(0.12 * side, 1.46, 0.06), Vector3(0.02 * side, 1.35, 0.135), 0.055, 0.038)
	_s.egg(Vector3(0.0, 1.47, -0.09), Vector3(0.15, 0.09, 0.09))
	_s.melt(0.0)
	_s.paint(Surface.CRYSTAL, ICE)
	_s.blade(Vector3(0.0, 1.32, 0.165), Vector3(0.0, 1.25, 0.170), 0.05, 0.04, Vector3.BACK, 1.0)
	_s.blade(Vector3(0.0, 1.31, 0.165), Vector3(0.0, 1.36, 0.165), 0.05, 0.04, Vector3.BACK, 1.0)


func _add_crown() -> void:
	_s.refine(1.3)
	_s.paint(Surface.METAL, SILVER)
	_s.hoop(Vector3(0.0, 1.745, 0.0), Vector2(0.106, 0.120), 0.018, Vector3(-6.0, 0.0, 0.0))
	_s.paint(Surface.CRYSTAL, ICE)
	for spike in 7:
		var angle := (spike - 3) * 0.52
		var out := Vector3(sin(angle) * 0.106, 0.0, cos(angle) * 0.120)
		var tall := 0.27 - 0.045 * absf(spike - 3)
		_s.blade(out + Vector3.UP * 1.75, out * 1.28 + Vector3.UP * (1.75 + tall), 0.052, 0.042, out, 0.9)
	_s.refine(1.0)


func _add_staff() -> void:
	_s.swing_from(SHOULDER_HEIGHT, -arm_swing * STAFF_SHARE)
	_s.paint(Surface.METAL, SILVER)
	_s.path([Vector3(0.345, 0.06, 0.25), Vector3(0.337, 1.0, 0.265), Vector3(0.337, 1.66, 0.28)], [0.016, 0.021, 0.024])
	_s.hoop(Vector3(0.337, 1.62, 0.28), Vector2(0.032, 0.032), 0.013)
	_s.paint(Surface.CRYSTAL, ICE)
	_s.blade(Vector3(0.337, 1.70, 0.28), Vector3(0.337, 2.06, 0.28), 0.105, 0.085, Vector3.BACK, 0.8)
	_s.blade(Vector3(0.337, 1.75, 0.28), Vector3(0.337, 1.60, 0.28), 0.105, 0.085, Vector3.BACK, 1.0)
	for side in SIDES:
		_s.blade(Vector3(0.337 + 0.02 * side, 1.70, 0.28), Vector3(0.337 + 0.15 * side, 1.90, 0.28), 0.062, 0.052, Vector3.BACK, 0.9)
		_s.blade(Vector3(0.337 + 0.02 * side, 1.68, 0.28), Vector3(0.337 + 0.14 * side, 1.66, 0.28), 0.050, 0.044, Vector3.BACK, 1.0)
	_s.stop_moving()
