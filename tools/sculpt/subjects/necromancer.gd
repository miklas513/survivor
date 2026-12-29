extends "res://tools/sculpt/parts/hero_recipe.gd"

const ROBE := Color(0.23, 0.19, 0.32)
const DARK_ROBE := Color(0.14, 0.12, 0.20)
const TRIM := Color(0.14, 0.50, 0.30)
const BONE := Color(0.80, 0.75, 0.60)
const HOLLOW := Color(0.02, 0.02, 0.03)
const SOUL := Color(0.28, 1.0, 0.56)
const WOOD := Color(0.27, 0.20, 0.16)


func build(sculpture: Sculpture) -> void:
	start(sculpture, 1800)
	leg_swing = 0.46
	arm_swing = 0.3
	for side in SIDES:
		add_robe_shoe(side, DARK_ROBE)
	_s.bob_with_steps()
	add_robe(ROBE, DARK_ROBE, 0.34, Vector2(10.0, 0.055))
	_add_trims()
	add_cape(DARK_ROBE, 0.20, 0.36)
	_add_hood()
	_add_skull()
	for side in SIDES:
		_add_shoulder(side)
		add_sleeved_arm(side, ROBE, TRIM, BONE, 1.0 if side < 0.0 else STAFF_SHARE)
	_add_scythe()


func _add_trims() -> void:
	_s.drape_from(HIP_HEIGHT, leg_swing * 0.85)
	_s.paint(Surface.CLOTH, TRIM)
	_s.hoop(Vector3(0.0, 0.13, -0.02), Vector2(0.340, 0.300), 0.020)
	for side in SIDES:
		_s.limb(Vector3(0.085 * side, 0.24, 0.29), Vector3(0.058 * side, 0.96, 0.165), 0.014, 0.012)
	_s.stop_moving()
	_s.paint(Surface.LEATHER, LEATHER)
	_s.hoop(Vector3(0.0, 0.99, 0.0), Vector2(0.168, 0.145), 0.024)
	_s.paint(Surface.BONE, BONE)
	_s.melt(0.012)
	_s.egg(Vector3(0.0, 1.0, 0.155), Vector3(0.046, 0.046, 0.032))
	_s.block(Vector3(0.0, 0.955, 0.160), Vector3(0.048, 0.034, 0.030))
	_s.paint(Surface.VOID, HOLLOW)
	_s.carve(func() -> void:
		for side in SIDES:
			_s.egg(Vector3(0.018 * side, 1.0, 0.186), Vector3(0.012, 0.012, 0.016))
	)
	_s.melt(0.0)


func _add_hood() -> void:
	_s.refine(1.3)
	_s.paint(Surface.CLOTH, ROBE)
	_s.melt(0.04)
	_s.egg(Vector3(0.0, 1.670, -0.010), Vector3(0.158, 0.180, 0.168))
	_s.limb(Vector3(0.0, 1.79, -0.05), Vector3(0.0, 1.80, -0.25), 0.095, 0.018)
	_s.skirt(Vector3(0.0, 1.24, 0.0), Vector3(0.0, 1.56, 0.0), 0.275, 0.120, 0.80, Vector2(7.0, 0.035))
	_s.melt(0.008)
	_s.paint(Surface.VOID, HOLLOW)
	_s.carve(func() -> void:
		_s.egg(Vector3(0.0, 1.645, 0.150), Vector3(0.104, 0.132, 0.130))
	)
	_s.melt(0.0)
	_s.paint(Surface.CLOTH, TRIM)
	_s.hoop(Vector3(0.0, 1.650, 0.118), Vector2(0.106, 0.133), 0.012, Vector3(82.0, 0.0, 0.0))
	_s.refine(1.0)


func _add_skull() -> void:
	_s.refine(1.5)
	_s.paint(Surface.BONE, BONE)
	_s.melt(0.022)
	_s.egg(Vector3(0.0, 1.685, 0.050), Vector3(0.080, 0.080, 0.085))
	_s.block(Vector3(0.0, 1.618, 0.092), Vector3(0.080, 0.070, 0.060), Vector3.ZERO, 1.25, 0.015)
	_s.melt(0.006)
	_s.block(Vector3(0.0, 1.558, 0.092), Vector3(0.068, 0.028, 0.064), Vector3(8.0, 0.0, 0.0), 1.1, 0.010)
	_s.paint(Surface.VOID, HOLLOW)
	_s.carve(func() -> void:
		for side in SIDES:
			_s.egg(Vector3(0.032 * side, 1.670, 0.130), Vector3(0.024, 0.020, 0.034), Vector3(0.0, 0.0, -14.0 * side))
		_s.egg(Vector3(0.0, 1.632, 0.128), Vector3(0.010, 0.015, 0.02))
		_s.block(Vector3(0.0, 1.578, 0.115), Vector3(0.066, 0.009, 0.05))
	)
	_s.melt(0.0)
	_s.paint(Surface.GLOW, SOUL)
	for side in SIDES:
		_s.egg(Vector3(0.032 * side, 1.669, 0.114), Vector3(0.014, 0.012, 0.012))
	_s.refine(1.0)


func _add_shoulder(side: float) -> void:
	_s.paint(Surface.BONE, BONE)
	_s.path([Vector3(0.17 * side, 1.43, 0.0), Vector3(0.275 * side, 1.49, 0.0), Vector3(0.315 * side, 1.64, 0.02)], [0.042, 0.035, 0.007])
	_s.path([Vector3(0.18 * side, 1.41, 0.08), Vector3(0.265 * side, 1.45, 0.12), Vector3(0.29 * side, 1.55, 0.15)], [0.030, 0.025, 0.006])


func _add_scythe() -> void:
	_s.swing_from(SHOULDER_HEIGHT, -arm_swing * STAFF_SHARE)
	_s.paint(Surface.BARK, WOOD, 0.5)
	_s.path([Vector3(0.36, 0.05, 0.24), Vector3(0.33, 0.7, 0.265), Vector3(0.345, 1.3, 0.265), Vector3(0.35, 2.0, 0.29)], [0.020, 0.024, 0.023, 0.024])
	_s.paint(Surface.BONE, BONE)
	_s.egg(Vector3(0.35, 1.93, 0.29), Vector3(0.050, 0.055, 0.050))
	_s.paint(Surface.METAL, STEEL)
	_s.melt(0.01)
	_s.path(
		[Vector3(0.35, 1.96, 0.29), Vector3(0.20, 2.03, 0.29), Vector3(0.03, 2.02, 0.29), Vector3(-0.12, 1.93, 0.29), Vector3(-0.22, 1.79, 0.29)],
		[0.050, 0.066, 0.056, 0.038, 0.007], 0.26, Vector3.BACK
	)
	_s.melt(0.0)
	_s.paint(Surface.GLOW, SOUL)
	_s.egg(Vector3(0.35, 1.945, 0.335), Vector3(0.018, 0.022, 0.014))
	_s.stop_moving()


func get_look() -> Dictionary:
	return {"brightness": 2.2, "rim_strength": 2.4, "rim_color": Color(0.52, 0.95, 0.72), "hero_glow": 1.2}
