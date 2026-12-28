extends "res://tools/models/gear/hero_gear.gd"


func _init() -> void:
	arm_swing = 0.5
	foot = Vector3(0.13, 0.1, 0.2)
	foot_size = Vector3(0.2, 0.18, 0.5)
	hand = Vector3(0.33, 0.73, 0.18)
	hand_size = Vector3(0.17, 0.17, 0.19)
	cuff = Vector3(0.33, 0.83, 0.11)
	cuff_size = Vector3(0.25, 0.06, 0.26)
	shoulder = Vector3(0.34, 1.23, 0.0)
	shoulder_radii = Vector3(0.18, 0.12, 0.21)
	plate = Vector3(0.0, 0.98, 0.17)
	plate_size = Vector3(0.28, 0.28, 0.08)
	necklace = Vector3(0.0, 1.27, 0.01)
	necklace_radii = Vector2(0.29, 0.26)
	pendant = Vector3(0.0, 1.09, 0.31)


func add_helmet(builder: RefCounted) -> void:
	builder.bob_with_steps()
	add_ring(builder, Vector3(0.0, 1.65, -0.02), Vector2(0.31, 0.31), PLATE)
	builder.add_box(Vector3(0.0, 1.66, 0.29), Vector3(0.14, 0.14, 0.05), TRIM, Vector3(0.0, 0.0, 45.0))
	builder.add_gem(Vector3(0.0, 1.66, 0.32), 0.07, 0.19, GEM, 4)
	for side in SIDES:
		builder.add_cone(Vector3(0.31 * side, 1.78, -0.06), 0.06, 0.34, TRIM, Vector3(-14.0, 0.0, -16.0 * side), 4)


func add_weapon(builder: RefCounted) -> void:
	hold_staff(builder)
	builder.add_box(Vector3(0.38, 1.5, 0.32), Vector3(0.15, 0.09, 0.15), TRIM)
	for side in SIDES:
		builder.add_cone(Vector3(0.38 + 0.13 * side, 1.62, 0.33), 0.06, 0.32, PLATE, Vector3(0.0, 0.0, -30.0 * side), 4)
	builder.add_box(Vector3(0.38, 1.1, 0.285), Vector3(0.1, 0.2, 0.1), PLATE, Vector3(5.0, 0.0, 0.0))
	builder.stop_swinging()
