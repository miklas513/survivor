extends "res://tools/models/gear/hero_gear.gd"


func _init() -> void:
	pendant = Vector3(0.0, 0.92, 0.29)
	plate = Vector3(0.0, 1.0, 0.17)


func add_helmet(builder: RefCounted) -> void:
	builder.bob_with_steps()
	var turn := Vector3(0.0, 45.0, 0.0)
	builder.add_tapered_box(Vector3(0.0, 1.69, 0.0), Vector3(0.55, 0.15, 0.55), 0.92, PLATE, turn)
	builder.add_box(Vector3(0.0, 1.63, 0.0), Vector3(0.59, 0.04, 0.59), TRIM, turn)
	builder.add_box(Vector3(0.0, 1.7, 0.36), Vector3(0.16, 0.16, 0.05), TRIM, Vector3(0.0, 0.0, 45.0))
	builder.add_gem(Vector3(0.0, 1.7, 0.39), 0.08, 0.22, GEM, 4)
	builder.add_cone(Vector3(0.34, 1.86, -0.06), 0.06, 0.3, TRIM, Vector3(-28.0, 0.0, -18.0), 4)


func add_weapon(builder: RefCounted) -> void:
	hold_staff(builder)
	builder.add_box(Vector3(0.4, 1.6, 0.33), Vector3(0.16, 0.09, 0.16), TRIM)
	for side in SIDES:
		builder.add_cone(Vector3(0.4 + 0.19 * side, 1.84, 0.34), 0.07, 0.44, PLATE, Vector3(0.0, 0.0, -14.0 * side), 4)
	builder.add_box(Vector3(0.4, 1.12, 0.29), Vector3(0.11, 0.2, 0.11), PLATE, Vector3(5.0, 0.0, 0.0))
	builder.stop_swinging()
