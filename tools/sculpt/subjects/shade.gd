extends "res://tools/sculpt/parts/wraith.gd"


func _init() -> void:
	cloth = Color(0.40, 0.36, 0.46)
	shroud = Color(0.24, 0.21, 0.30)
	bone = Color(0.55, 0.50, 0.58)
	hollow = Color(0.008, 0.006, 0.012)
	glow = Color(1.0, 0.94, 0.86)
	size = 0.92


func add_face(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.042 * side, 1.625, 0.090), Vector3(0.026, 0.013, 0.014), Vector3(0.0, 0.0, 18.0 * side))
	s.refine(1.0)


func get_look() -> Dictionary:
	return {"brightness": 1.5, "eye_glow": 2.0, "veil_color": Color(0.52, 0.49, 0.60), "veil_strength": 0.75}
