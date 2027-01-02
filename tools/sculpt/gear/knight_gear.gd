extends "res://tools/sculpt/gear/gear_recipe.gd"

const GreatHelm := preload("res://tools/sculpt/parts/great_helm.gd")


func add_helmet() -> void:
	start_plate(&"helmet", 330)
	_s.refine(1.3)
	GreatHelm.add_great_helm(_s, WORN_METAL)
	_s.paint(Surface.METAL, WORN_METAL)
	_s.limb(Vector3(0.0, 1.50, 0.02), Vector3(0.0, 1.55, 0.015), 0.128, 0.118, 1.12)
	start_trim(&"helmet", 130)
	_s.hoop(Vector3(0.0, 1.735, 0.0), Vector2(0.139, 0.150), 0.013)
	_s.limb(Vector3(0.0, 1.51, 0.178), Vector3(0.0, 1.73, 0.162), 0.011, 0.014)
	_s.limb(Vector3(0.0, 1.865, -0.02), Vector3(0.0, 1.745, 0.150), 0.012, 0.012)
	start_gem(&"helmet")
	_s.egg(Vector3(0.0, 1.748, 0.166), Vector3(0.019, 0.024, 0.014))
	start_own(&"helmet", 100)
	GreatHelm.add_plume(_s)
	_s.refine(1.0)


func add_chest() -> void:
	start_plate(&"chest", 300)
	_s.melt(0.02)
	_s.egg(Vector3(0.0, 1.27, 0.02), Vector3(0.212, 0.20, 0.168))
	_s.limb(Vector3(0.0, 1.16, 0.165), Vector3(0.0, 1.38, 0.16), 0.03, 0.02)
	_s.melt(0.0)
	_s.skirt(Vector3(0.0, 0.97, 0.0), Vector3(0.0, 1.14, 0.01), 0.205, 0.178, 0.86, Vector2.ZERO)
	for side in SIDES:
		on_arm(side)
		_s.egg(Vector3(0.262 * side, 1.43, 0.0), Vector3(0.132, 0.108, 0.144), Vector3(0.0, 0.0, -24.0 * side))
	start_trim(&"chest", 190)
	_s.hoop(Vector3(0.0, 1.10, 0.012), Vector2(0.192, 0.165), 0.011)
	_s.hoop(Vector3(0.0, 0.985, 0.0), Vector2(0.203, 0.175), 0.011)
	for side in SIDES:
		_s.limb(Vector3(0.025 * side, 1.18, 0.186), Vector3(0.12 * side, 1.36, 0.145), 0.014, 0.012)
	for side in SIDES:
		on_arm(side)
		_s.hoop(Vector3(0.275 * side, 1.395, 0.0), Vector2(0.126, 0.139), 0.011, Vector3(0.0, 0.0, -24.0 * side))


func add_gloves() -> void:
	start_plate(&"gloves", 130)
	for side in SIDES:
		on_arm(side)
		_s.limb(Vector3(0.327 * side, 1.09, 0.02), Vector3(0.335 * side, 1.03, 0.15), 0.070, 0.055)
		_s.egg(Vector3(0.337 * side, 1.015, 0.21), Vector3(0.060, 0.060, 0.060))
	start_trim(&"gloves", 80)
	for side in SIDES:
		on_arm(side)
		_s.hoop(Vector3(0.327 * side, 1.09, 0.02), Vector2(0.069, 0.069), 0.014, Vector3(65.0, 0.0, 0.0))


func add_boots() -> void:
	start_plate(&"boots", 170)
	for side in SIDES:
		on_shin(side)
		_s.melt(0.015)
		_s.limb(Vector3(0.133 * side, 0.38, 0.0), Vector3(0.14 * side, 0.12, -0.015), 0.082, 0.066)
		_s.limb(Vector3(0.14 * side, 0.075, -0.055), Vector3(0.168 * side, 0.058, 0.18), 0.072, 0.050)
		_s.melt(0.0)
	start_trim(&"boots", 90)
	for side in SIDES:
		on_shin(side)
		_s.hoop(Vector3(0.133 * side, 0.385, 0.0), Vector2(0.081, 0.081), 0.014)
		_s.limb(Vector3(0.137 * side, 0.36, 0.075), Vector3(0.142 * side, 0.16, 0.052), 0.013, 0.011)


func add_amulet() -> void:
	start_trim(&"amulet", 110)
	_s.hoop(Vector3(0.0, 1.42, 0.045), Vector2(0.135, 0.15), 0.013, Vector3(32.0, 0.0, 0.0))
	_s.egg(Vector3(0.0, 1.325, 0.188), Vector3(0.042, 0.05, 0.018))
	start_gem(&"amulet")
	_s.egg(Vector3(0.0, 1.325, 0.202), Vector3(0.025, 0.032, 0.016))


func add_weapon() -> void:
	var hand := Vector3(0.337, 1.01, 0.225)
	var way := Vector3(0.16, 0.82, 0.42).normalized()
	var across := Vector3(0.95, -0.18, 0.0).normalized()
	start_plate(&"weapon", 60)
	on_arm(1.0)
	_s.blade(hand + way * 0.12, hand + way * 0.78, 0.048, 0.056, Vector3(0.0, -0.45, 0.9), 0.4)
	start_trim(&"weapon", 90)
	on_arm(1.0)
	_s.limb(hand + way * 0.1 - across * 0.12, hand + way * 0.1 + across * 0.12, 0.026, 0.026)
	for side in SIDES:
		_s.limb(hand + way * 0.1 + across * 0.12 * side, hand + way * 0.17 + across * 0.16 * side, 0.024, 0.008)
	start_gem(&"weapon")
	on_arm(1.0)
	_s.egg(hand + way * 0.1, Vector3(0.036, 0.036, 0.036))
