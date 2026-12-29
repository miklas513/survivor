extends "res://tools/sculpt/parts/demon.gd"

const RAG := Color(0.28, 0.20, 0.14)


func _init() -> void:
	skin = Color(0.50, 0.49, 0.40)
	limbs = Color(0.42, 0.33, 0.29)
	glow = Color(1.0, 0.30, 0.12)
	relief = 0.4
	stoop = 20.0
	size = 1.38
	bulk = 1.22
	has_horns = false
	triangles = 1350


func add_clothes(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.4)
	s.paint(Surface.CLOTH, RAG, 1.9)
	s.skirt(Vector3(0.0, 0.46, 0.0), Vector3(0.0, 0.84, 0.0), 0.255, 0.195, 0.85, Vector2(7.0, 0.055))
	s.stop_moving()
	s.paint(Surface.LEATHER, RAG.darkened(0.3))
	s.hoop(Vector3(0.0, 0.84, 0.0), Vector2(0.196, 0.160), 0.022)
