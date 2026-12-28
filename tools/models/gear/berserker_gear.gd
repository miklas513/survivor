extends "res://tools/models/gear/hero_gear.gd"


func _init() -> void:
	hip_height = 0.6
	shoulder_height = 1.2
	leg_swing = 0.85
	arm_swing = 0.65
	foot = Vector3(0.17, 0.11, 0.1)
	foot_size = Vector3(0.25, 0.22, 0.42)
	hand = Vector3(0.45, 0.83, 0.1)
	hand_size = Vector3(0.24, 0.17, 0.26)
	cuff = Vector3(0.45, 0.93, 0.06)
	cuff_size = Vector3(0.26, 0.06, 0.28)
	shoulder = Vector3(0.4, 1.32, -0.01)
	shoulder_radii = Vector3(0.21, 0.15, 0.24)
	plate = Vector3(0.0, 0.98, 0.21)
	plate_size = Vector3(0.34, 0.26, 0.08)
	necklace = Vector3(0.0, 1.27, 0.0)
	necklace_radii = Vector2(0.37, 0.31)
	pendant = Vector3(0.0, 0.93, 0.3)


func add_helmet(builder: RefCounted) -> void:
	builder.bob_with_steps()
	builder.add_box(Vector3(0.0, 1.61, 0.0), Vector3(0.61, 0.08, 0.59), PLATE)
	builder.add_tapered_box(Vector3(0.0, 1.81, -0.04), Vector3(0.09, 0.2, 0.52), 0.6, TRIM)
	builder.add_gem(Vector3(0.0, 1.64, 0.32), 0.07, 0.2, GEM, 4)
	for side in SIDES:
		builder.add_box(Vector3(0.39 * side, 1.7, 0.0), Vector3(0.07, 0.19, 0.19), TRIM, Vector3(0.0, 0.0, 18.0 * side))


func add_weapon(builder: RefCounted) -> void:
	builder.bob_with_steps()
	for side in SIDES:
		builder.swing_from(shoulder_height, -arm_swing * side)
		builder.add_tapered_box(Vector3(0.47 * side, 0.92, 0.72), Vector3(0.09, 0.2, 0.16), 1.7, PLATE)
		builder.add_box(Vector3(0.47 * side, 0.74, 0.72), Vector3(0.12, 0.17, 0.17), TRIM)
		builder.add_cone(Vector3(0.47 * side, 0.74, 0.88), 0.07, 0.2, TRIM, Vector3(90.0, 0.0, 0.0), 4)
		builder.stop_swinging()
