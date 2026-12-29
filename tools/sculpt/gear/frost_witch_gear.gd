extends "res://tools/sculpt/gear/robed_gear.gd"

const ICE := Color(0.50, 0.84, 1.0)


func add_helmet() -> void:
	start_own(&"helmet", 150)
	_s.paint(Surface.CRYSTAL, ICE)
	for spike in 7:
		var angle := (spike - 3) * 0.55
		var out := Vector3(sin(angle) * 0.110, 0.0, cos(angle) * 0.126)
		var tall := 0.29 - 0.05 * absf(spike - 3)
		_s.blade(out + Vector3.UP * 1.74, out * 1.30 + Vector3.UP * (1.74 + tall), 0.062, 0.030, out, 0.85)
	start_trim(&"helmet", 110)
	_s.hoop(Vector3(0.0, 1.735, 0.0), Vector2(0.111, 0.126), 0.015, Vector3(-6.0, 0.0, 0.0))
	_s.hoop(Vector3(0.0, 1.775, 0.004), Vector2(0.116, 0.131), 0.009, Vector3(-6.0, 0.0, 0.0))
	start_gem(&"helmet")
	_s.egg(Vector3(0.0, 1.770, 0.146), Vector3(0.022, 0.032, 0.015))


func add_weapon() -> void:
	start_plate(&"weapon", 110)
	on_arm(1.0, staff_share)
	for side in SIDES:
		_s.path([Vector3(0.337 + 0.03 * side, 1.62, 0.28), Vector3(0.337 + 0.13 * side, 1.74, 0.28), Vector3(0.337 + 0.115 * side, 1.92, 0.28)], [0.026, 0.024, 0.006])
	_s.limb(Vector3(0.337, 1.14, 0.267), Vector3(0.337, 1.32, 0.270), 0.032, 0.032)
	start_trim(&"weapon", 90)
	add_staff_rings([Vector3(0.337, 1.14, 0.267), Vector3(0.337, 1.32, 0.270), Vector3(0.337, 1.62, 0.279)], 0.036)
	start_gem(&"weapon")
	on_arm(1.0, staff_share)
	_s.egg(Vector3(0.337, 1.63, 0.316), Vector3(0.020, 0.026, 0.016))
