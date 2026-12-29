extends "res://tools/sculpt/parts/demon.gd"


func _init() -> void:
	skin = Color(0.50, 0.42, 0.31)
	limbs = Color(0.37, 0.31, 0.24)
	claws = Color(0.20, 0.20, 0.21)
	horn = Color(0.24, 0.20, 0.17)
	fangs = Color(0.52, 0.51, 0.46)
	glow = Color(1.0, 0.60, 0.12)
	surface = Surface.STONE
	relief = 0.35
	size = 1.12
	bulk = 1.06
	wing_span = 1.0
	triangles = 1650


func add_clothes(s: Sculpture) -> void:
	s.paint(Surface.GLOW, glow)
	s.path([Vector3(0.02, 1.26, 0.192), Vector3(-0.02, 1.17, 0.205), Vector3(0.03, 1.08, 0.178), Vector3(0.0, 0.98, 0.142)], [0.004, 0.016, 0.013, 0.003])
	for side in SIDES:
		s.path([Vector3(-0.01, 1.17, 0.203), Vector3(0.08 * side, 1.20, 0.188), Vector3(0.14 * side, 1.16, 0.165)], [0.012, 0.010, 0.003])


func get_look() -> Dictionary:
	return {"eye_glow": 1.5}
