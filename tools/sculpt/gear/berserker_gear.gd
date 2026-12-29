extends "res://tools/sculpt/gear/gear_recipe.gd"

const HORN := Color(0.80, 0.73, 0.58)


func _init() -> void:
	shoulder_height = 1.42
	leg_swing = 0.65
	arm_swing = 0.42
	torso = Vector3(0.0, 1.13, 0.022)
	torso_radii = Vector3(0.196, 0.155, 0.152)
	shoulder = Vector3(0.275, 1.44, 0.0)
	shoulder_radii = Vector3(0.140, 0.090, 0.138)
	elbow = Vector3(0.352, 1.125, 0.01)
	wrist = Vector3(0.345, 1.04, 0.140)
	bracer_radii = Vector2(0.080, 0.066)
	shin_radii = Vector2(0.104, 0.080)
	pendant = Vector3(0.0, 1.235, 0.215)
	collar_radii = Vector2(0.165, 0.185)


func add_helmet() -> void:
	start_plate(&"helmet", 200)
	_s.refine(1.2)
	_s.melt(0.012)
	_s.egg(Vector3(0.0, 1.755, 0.015), Vector3(0.150, 0.150, 0.158))
	for side in SIDES:
		_s.limb(Vector3(0.118 * side, 1.72, 0.075), Vector3(0.108 * side, 1.57, 0.105), 0.036, 0.022)
	_s.melt(0.0)
	_s.carve(func() -> void:
		_s.block(Vector3(0.0, 1.60, 0.11), Vector3(0.175, 0.21, 0.3))
		_s.block(Vector3(0.0, 1.55, -0.06), Vector3(0.4, 0.21, 0.22))
	)
	start_trim(&"helmet", 130)
	_s.hoop(Vector3(0.0, 1.735, 0.015), Vector2(0.151, 0.159), 0.013)
	_s.limb(Vector3(0.0, 1.90, -0.06), Vector3(0.0, 1.76, 0.172), 0.016, 0.018)
	_s.limb(Vector3(0.0, 1.76, 0.176), Vector3(0.0, 1.650, 0.194), 0.018, 0.011)
	start_gem(&"helmet")
	_s.egg(Vector3(0.0, 1.765, 0.192), Vector3(0.018, 0.022, 0.014))
	start_own(&"helmet", 130)
	_s.paint(Surface.BONE, HORN)
	_s.melt(0.01)
	for side in SIDES:
		_s.path(
			[Vector3(0.13 * side, 1.79, 0.01), Vector3(0.255 * side, 1.81, 0.025), Vector3(0.335 * side, 1.92, 0.05), Vector3(0.325 * side, 2.10, 0.09)],
			[0.058, 0.048, 0.034, 0.007]
		)
	_s.refine(1.0)


func add_weapon() -> void:
	start_plate(&"weapon", 150)
	for side in SIDES:
		hold(Vector3(0.22 * side, 0.70, 0.68), side)
		_s.block(Vector3(0.0, 0.47, 0.105), Vector3(0.046, 0.18, 0.13), Vector3(90.0, 0.0, 0.0), 2.0, 0.006)
		_s.path([Vector3(0.0, 0.70, 0.145), Vector3(0.0, 0.55, 0.210), Vector3(0.0, 0.39, 0.210), Vector3(0.0, 0.22, 0.130)], [0.008, 0.044, 0.044, 0.008], 0.5, Vector3.RIGHT)
	start_trim(&"weapon", 110)
	for side in SIDES:
		hold(Vector3(0.22 * side, 0.70, 0.68), side)
		_s.hoop(Vector3(0.0, 0.37, 0.0), Vector2(0.030, 0.030), 0.012)
		_s.hoop(Vector3(0.0, 0.57, 0.0), Vector2(0.030, 0.030), 0.012)
		_s.limb(Vector3(0.0, 0.58, 0.0), Vector3(0.0, 0.69, 0.0), 0.022, 0.004)
	start_gem(&"weapon")
	for side in SIDES:
		hold(Vector3(0.22 * side, 0.70, 0.68), side)
		_s.egg(Vector3(0.0, 0.47, 0.075), Vector3(0.034, 0.024, 0.024))
