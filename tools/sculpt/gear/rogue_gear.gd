extends "res://tools/sculpt/gear/gear_recipe.gd"


func _init() -> void:
	shoulder_height = 1.42
	leg_swing = 0.72
	arm_swing = 0.5
	torso = Vector3(0.0, 1.19, 0.018)
	torso_radii = Vector3(0.184, 0.175, 0.150)
	shoulder = Vector3(0.225, 1.405, 0.0)
	shoulder_radii = Vector3(0.108, 0.074, 0.112)
	pendant = Vector3(0.0, 1.22, 0.172)
	collar_radii = Vector2(0.165, 0.17)


func add_helmet() -> void:
	start_plate(&"helmet", 110)
	_s.melt(0.012)
	_s.egg(Vector3(0.0, 1.735, 0.100), Vector3(0.088, 0.030, 0.050))
	_s.limb(Vector3(0.0, 1.745, 0.140), Vector3(0.0, 1.655, 0.155), 0.022, 0.010)
	for side in SIDES:
		_s.limb(Vector3(0.078 * side, 1.725, 0.10), Vector3(0.086 * side, 1.60, 0.105), 0.022, 0.012)
	start_trim(&"helmet", 80)
	_s.hoop(Vector3(0.0, 1.655, 0.118), Vector2(0.104, 0.126), 0.010, Vector3(82.0, 0.0, 0.0))
	start_gem(&"helmet")
	_s.egg(Vector3(0.0, 1.748, 0.155), Vector3(0.015, 0.020, 0.012))


func add_weapon() -> void:
	start_plate(&"weapon", 110)
	for side in SIDES:
		hold(Vector3(0.12 * side, 0.52, 0.85), side)
		_s.blade(Vector3(0.0, 0.08, 0.0), Vector3(0.0, 0.60, 0.0), 0.096, 0.040, Vector3.BACK, 0.6)
		_s.blade(Vector3(0.03, 0.12, 0.0), Vector3(0.095, 0.30, 0.0), 0.045, 0.030, Vector3.BACK, 0.9)
	start_trim(&"weapon", 100)
	for side in SIDES:
		hold(Vector3(0.12 * side, 0.52, 0.85), side)
		_s.path([Vector3(-0.11, 0.13, 0.0), Vector3(0.0, 0.078, 0.0), Vector3(0.11, 0.13, 0.0)], [0.011, 0.026, 0.011])
	start_gem(&"weapon")
	for side in SIDES:
		hold(Vector3(0.12 * side, 0.52, 0.85), side)
		_s.egg(Vector3(0.0, 0.085, 0.018), Vector3(0.018, 0.018, 0.016))
