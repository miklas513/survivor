extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const CLEAR := Color(0.58, 0.58, 0.58)


func build(s: Sculpture) -> void:
	s.cell = 0.013
	s.triangles = 260
	s.paint(Surface.MINERAL, CLEAR)
	s.spar(Vector3(0.0, -0.06, 0.0), Vector3(0.02, 0.44, 0.01), 0.36, 0.32, 0.42)
	s.spar(Vector3(0.0, 0.06, 0.0), Vector3(-0.02, -0.40, 0.0), 0.35, 0.31, 0.60)
	s.spar(Vector3(0.08, -0.12, 0.05), Vector3(0.24, 0.22, 0.12), 0.17, 0.14, 0.40, true)
	s.spar(Vector3(-0.08, -0.12, -0.03), Vector3(-0.22, 0.16, -0.10), 0.15, 0.13, 0.40)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 2.6, "rim_strength": 0.6, "rim_color": Color(0.9, 0.9, 0.9), "eye_glow": 2.2}
