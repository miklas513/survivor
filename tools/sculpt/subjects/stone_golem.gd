extends "res://tools/sculpt/parts/golem.gd"


func _init() -> void:
	rock = Color(0.54, 0.46, 0.35)
	shade = Color(0.40, 0.345, 0.28)
	pale = Color(0.64, 0.58, 0.47)
	glow = Color(1.0, 0.50, 0.12)
	growth = 0.9
	size = 1.06


func add_chest(s: Sculpture) -> void:
	super(s)
	s.paint(Surface.FLAME, glow)
	s.path([Vector3(0.0, 1.40, -0.17), Vector3(-0.03, 1.26, -0.20), Vector3(0.03, 1.14, -0.18)], [0.018, 0.036, 0.014])


func add_forearm(s: Sculpture, side: float) -> void:
	s.paint(Surface.METAL, RUST)
	s.hoop(Vector3(0.570 * side, 0.955, 0.035), Vector2(0.135, 0.140), 0.028, Vector3(-14.0, 0.0, 0.0))


func get_look() -> Dictionary:
	return {"brightness": 1.5, "rim_strength": 0.6, "eye_glow": 1.7}
