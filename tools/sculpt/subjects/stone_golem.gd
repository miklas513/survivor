extends "res://tools/sculpt/parts/golem.gd"


func _init() -> void:
	rock = Color(0.55, 0.47, 0.35)
	shade = Color(0.37, 0.30, 0.22)
	glow = Color(1.0, 0.50, 0.12)
	size = 1.06


func add_forearm(s: Sculpture, side: float) -> void:
	s.paint(Surface.METAL, RUST)
	s.hoop(Vector3(0.562 * side, 0.90, 0.055), Vector2(0.160, 0.165), 0.026, Vector3(-14.0, 0.0, 0.0))


func get_look() -> Dictionary:
	return {"brightness": 1.35, "rim_strength": 0.7, "eye_glow": 1.7}
