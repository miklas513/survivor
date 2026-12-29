extends "res://tools/sculpt/gear/gear_recipe.gd"


func _init() -> void:
	hip_height = 0.9
	knee_height = 0.48
	shoulder_height = 1.4
	leg_swing = 0.5
	knee_bend = 0.0
	arm_swing = 0.3


func add_helmet() -> void:
	start_plate(&"helmet", 130)
	_s.skirt(Vector3(0.0, 1.765, 0.0), Vector3(0.0, 1.85, -0.008), 0.142, 0.124, 1.0, Vector2.ZERO)
	for side in SIDES:
		_s.path([Vector3(0.12 * side, 1.80, 0.02), Vector3(0.19 * side, 1.88, 0.0), Vector3(0.195 * side, 2.0, -0.03)], [0.028, 0.022, 0.007])
	start_trim(&"helmet", 110)
	_s.hoop(Vector3(0.0, 1.768, 0.0), Vector2(0.143, 0.143), 0.014)
	_s.hoop(Vector3(0.0, 1.85, -0.008), Vector2(0.123, 0.123), 0.012)
	_s.egg(Vector3(0.0, 1.81, 0.14), Vector3(0.05, 0.056, 0.022))
	start_gem(&"helmet")
	_s.egg(Vector3(0.0, 1.81, 0.158), Vector3(0.028, 0.034, 0.018))


func add_chest() -> void:
	start_plate(&"chest", 260)
	_s.melt(0.02)
	_s.egg(Vector3(0.0, 1.17, 0.03), Vector3(0.172, 0.155, 0.142))
	_s.melt(0.0)
	for side in SIDES:
		_s.egg(Vector3(0.215 * side, 1.415, 0.0), Vector3(0.12, 0.07, 0.125), Vector3(0.0, 0.0, -26.0 * side))
		_s.limb(Vector3(0.24 * side, 1.45, 0.0), Vector3(0.34 * side, 1.52, -0.02), 0.032, 0.008)
	start_trim(&"chest", 170)
	for side in SIDES:
		_s.hoop(Vector3(0.225 * side, 1.39, 0.0), Vector2(0.117, 0.122), 0.014, Vector3(0.0, 0.0, -26.0 * side))
	_s.hoop(Vector3(0.0, 1.06, 0.015), Vector2(0.162, 0.140), 0.014)


func add_gloves() -> void:
	start_plate(&"gloves", 130)
	for side in SIDES:
		on_arm(side, 1.0 if side < 0.0 else 0.35)
		_s.limb(Vector3(0.30 * side, 1.10, 0.04), Vector3(0.31 * side, 1.055, 0.15), 0.082, 0.099)
		_s.egg(Vector3(0.322 * side, 1.04, 0.265), Vector3(0.048, 0.046, 0.054))
	start_trim(&"gloves", 80)
	for side in SIDES:
		on_arm(side, 1.0 if side < 0.0 else 0.35)
		_s.hoop(Vector3(0.311 * side, 1.045, 0.185), Vector2(0.094, 0.094), 0.014, Vector3(68.0, 0.0, 0.0))


func add_boots() -> void:
	start_plate(&"boots", 120)
	for side in SIDES:
		on_leg(side)
		_s.limb(Vector3(0.12 * side, 0.068, -0.035), Vector3(0.148 * side, 0.056, 0.23), 0.068, 0.048)
	start_trim(&"boots", 70)
	for side in SIDES:
		on_leg(side)
		_s.limb(Vector3(0.147 * side, 0.09, 0.19), Vector3(0.152 * side, 0.10, 0.275), 0.028, 0.012)


func add_amulet() -> void:
	start_trim(&"amulet", 110)
	_s.hoop(Vector3(0.0, 1.36, 0.045), Vector2(0.155, 0.165), 0.013, Vector3(30.0, 0.0, 0.0))
	_s.egg(Vector3(0.0, 1.10, 0.185), Vector3(0.044, 0.052, 0.02))
	start_gem(&"amulet")
	_s.egg(Vector3(0.0, 1.10, 0.202), Vector3(0.027, 0.034, 0.018))


func add_weapon() -> void:
	start_plate(&"weapon", 130)
	on_arm(1.0, 0.35)
	for side in SIDES:
		_s.path([Vector3(0.335 + 0.07 * side, 1.76, 0.29), Vector3(0.335 + 0.145 * side, 1.90, 0.29), Vector3(0.335 + 0.115 * side, 2.08, 0.29)], [0.028, 0.024, 0.007])
	_s.limb(Vector3(0.325, 1.12, 0.277), Vector3(0.318, 1.32, 0.279), 0.036, 0.036)
	start_trim(&"weapon", 90)
	on_arm(1.0, 0.35)
	_s.hoop(Vector3(0.325, 1.12, 0.277), Vector2(0.037, 0.037), 0.013)
	_s.hoop(Vector3(0.318, 1.32, 0.279), Vector2(0.037, 0.037), 0.013)
	_s.hoop(Vector3(0.33, 1.72, 0.289), Vector2(0.044, 0.044), 0.016)
	start_gem(&"weapon")
	on_arm(1.0, 0.35)
	_s.egg(Vector3(0.33, 1.72, 0.335), Vector3(0.024, 0.03, 0.02))
