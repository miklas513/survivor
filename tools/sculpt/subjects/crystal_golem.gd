extends "res://tools/sculpt/parts/golem.gd"


func _init() -> void:
	rock = Color(0.175, 0.180, 0.200)
	shade = Color(0.115, 0.118, 0.135)
	pale = Color(0.245, 0.245, 0.260)
	core = Color(0.035, 0.035, 0.042)
	crystal = Color(0.085, 0.315, 0.450)
	glow = Color(0.36, 0.80, 0.92)
	size = 1.2
	crystal_length = 0.85
	arm_reach = 0.96
	triangles = 1700


func add_forearm(s: Sculpture, side: float) -> void:
	add_crystal(s, Vector3(0.50 * side, 1.44, 0.0), Vector3(0.24 * side, 0.36, -0.05), 0.15)
	add_crystal(s, Vector3(0.56 * side, 0.92, -0.04), Vector3(0.06 * side, 0.18, -0.26), 0.12, true)
	for claw in 3:
		add_crystal(s, Vector3((0.545 + 0.080 * (claw - 1)) * side, 0.56, 0.20), Vector3(0.0, -0.20, 0.08), 0.060)


func get_look() -> Dictionary:
	return {"brightness": 1.55, "rim_strength": 0.8, "rim_color": Color(0.58, 0.66, 0.74), "eye_glow": 1.5}
