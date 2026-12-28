extends "res://tools/models/gear/hero_gear.gd"


func _init() -> void:
	hip_height = 0.58
	leg_swing = 0.9
	arm_swing = 0.7
	foot = Vector3(0.13, 0.1, 0.08)
	foot_size = Vector3(0.22, 0.2, 0.37)
	hand = Vector3(0.35, 0.78, 0.12)
	hand_size = Vector3(0.19, 0.17, 0.2)
	cuff = Vector3(0.345, 0.9, 0.06)
	cuff_size = Vector3(0.2, 0.07, 0.21)
	shoulder = Vector3(0.33, 1.13, 0.0)
	shoulder_radii = Vector3(0.17, 0.12, 0.18)
	plate = Vector3(0.0, 0.97, 0.18)
	plate_size = Vector3(0.32, 0.28, 0.08)
	necklace = Vector3(0.0, 1.22, 0.02)
	necklace_radii = Vector2(0.31, 0.28)
	pendant = Vector3(0.0, 1.06, 0.27)


func add_helmet(builder: RefCounted) -> void:
	builder.bob_with_steps()
	add_ring(builder, Vector3(0.0, 1.61, -0.03), Vector2(0.34, 0.34), PLATE)
	builder.add_gem(Vector3(0.0, 1.62, 0.31), 0.07, 0.18, GEM, 4)
	for side in SIDES:
		builder.add_cone(Vector3(0.33 * side, 1.74, -0.12), 0.07, 0.42, TRIM, Vector3(-52.0, 0.0, -10.0 * side), 4)


func add_weapon(builder: RefCounted) -> void:
	builder.bob_with_steps()
	for side in SIDES:
		builder.swing_from(shoulder_height, -arm_swing * side)
		builder.add_box(Vector3(0.36 * side, 0.77, 0.27), Vector3(0.26, 0.13, 0.08), TRIM)
		builder.add_cone(Vector3(0.36 * side, 0.82, 0.5), 0.075, 0.42, PLATE, Vector3(86.0, 0.0, 0.0), 4)
		builder.stop_swinging()
