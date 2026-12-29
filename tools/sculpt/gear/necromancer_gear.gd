extends "res://tools/sculpt/gear/robed_gear.gd"


func _init() -> void:
	super()
	arm_swing = 0.3
	pendant = Vector3(0.0, 1.19, 0.195)
	collar_radii = Vector2(0.185, 0.185)


func add_helmet() -> void:
	start_plate(&"helmet", 140)
	for spike in 5:
		var angle := (spike - 2) * 0.62
		var out := Vector3(sin(angle) * 0.156, 0.0, cos(angle) * 0.160 - 0.01)
		var tall := 0.23 - 0.045 * absf(spike - 2)
		_s.blade(out + Vector3.UP * 1.775, out * 1.16 + Vector3.UP * (1.775 + tall), 0.062, 0.032, out, 0.9)
	start_trim(&"helmet", 90)
	_s.hoop(Vector3(0.0, 1.770, -0.01), Vector2(0.152, 0.162), 0.015, Vector3(-6.0, 0.0, 0.0))
	start_gem(&"helmet")
	_s.egg(Vector3(0.0, 1.792, 0.160), Vector3(0.022, 0.030, 0.015))


func add_weapon() -> void:
	start_plate(&"weapon", 120)
	on_arm(1.0, staff_share)
	_s.melt(0.01)
	_s.path(
		[Vector3(0.34, 1.975, 0.29), Vector3(0.20, 2.045, 0.29), Vector3(0.03, 2.030, 0.29), Vector3(-0.13, 1.935, 0.29), Vector3(-0.24, 1.770, 0.29)],
		[0.050, 0.072, 0.062, 0.042, 0.007], 0.36, Vector3.BACK
	)
	_s.path([Vector3(0.36, 1.96, 0.29), Vector3(0.45, 2.00, 0.29), Vector3(0.49, 2.10, 0.29)], [0.034, 0.026, 0.006])
	start_trim(&"weapon", 90)
	add_staff_rings([Vector3(0.343, 1.20, 0.265), Vector3(0.345, 1.36, 0.267), Vector3(0.349, 1.84, 0.286)], 0.034)
	start_gem(&"weapon")
	on_arm(1.0, staff_share)
	_s.egg(Vector3(0.35, 1.93, 0.340), Vector3(0.026, 0.032, 0.018))
