extends "res://tools/sculpt/parts/armored_knight.gd"

const CREST := Color(0.10, 0.09, 0.13)
const CREST_BLADES := 5


func _init() -> void:
	steel = Color(0.24, 0.24, 0.28)
	trim = Color(0.46, 0.46, 0.52)
	cloth = Color(0.09, 0.12, 0.16)
	glow = Color(0.42, 0.95, 0.90)
	blade = Color(0.70, 0.74, 0.78)
	size = 1.27


func add_horns(s: Sculpture) -> void:
	s.paint(Surface.METAL, trim)
	for spike in CREST_BLADES:
		var share := spike / float(CREST_BLADES - 1) - 0.5
		var root := Vector3(share * 0.25, 1.80 + 0.05 * (0.5 - absf(share)), 0.06 - absf(share) * 0.12)
		s.blade(root, root + Vector3(share * 0.16, 0.30 - 0.34 * absf(share), -0.02), 0.055, 0.026, Vector3.BACK, 0.8)
	s.paint(Surface.CLOTH, CREST, 1.8)
	s.path([Vector3(0.0, 1.80, -0.08), Vector3(0.0, 1.62, -0.24), Vector3(0.0, 1.30, -0.30)], [0.10, 0.14, 0.06], 0.4)


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 1.0, "rim_color": Color(0.60, 0.80, 0.86), "eye_glow": 1.7}
