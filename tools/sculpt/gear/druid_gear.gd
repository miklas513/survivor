extends "res://tools/sculpt/gear/robed_gear.gd"

const LEAF := Color(0.30, 0.52, 0.14)


func add_helmet() -> void:
	start_plate(&"helmet", 130)
	for side in SIDES:
		for leaf in 3:
			var angle := (0.30 + 0.55 * leaf) * side
			var place := Vector3(sin(angle) * 0.112, 1.735, cos(angle) * 0.130)
			_s.limb(place, place * Vector3(1.22, 1.0, 1.22) + Vector3(0.0, 0.085, 0.0), 0.034, 0.005, 0.4, Vector3(sin(angle), 0.0, cos(angle)))
	start_trim(&"helmet", 90)
	_s.hoop(Vector3(0.0, 1.730, 0.0), Vector2(0.110, 0.128), 0.015, Vector3(-8.0, 0.0, 0.0))
	start_gem(&"helmet")
	_s.egg(Vector3(0.0, 1.748, 0.140), Vector3(0.022, 0.030, 0.015))


func add_weapon() -> void:
	start_plate(&"weapon", 100)
	on_arm(1.0, staff_share)
	for side in SIDES:
		_s.path([Vector3(0.345 + 0.09 * side, 1.73, 0.28), Vector3(0.345 + 0.175 * side, 1.87, 0.28), Vector3(0.345 + 0.150 * side, 2.04, 0.28)], [0.030, 0.027, 0.006])
	start_trim(&"weapon", 90)
	add_staff_rings([Vector3(0.336, 1.20, 0.267), Vector3(0.326, 1.42, 0.270), Vector3(0.344, 1.66, 0.279)], 0.038)
	start_gem(&"weapon")
	on_arm(1.0, staff_share)
	_s.egg(Vector3(0.344, 1.68, 0.318), Vector3(0.022, 0.028, 0.018))
