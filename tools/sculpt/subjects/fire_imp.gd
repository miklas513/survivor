extends "res://tools/sculpt/parts/demon.gd"

const RAG := Color(0.20, 0.13, 0.10)
const EMBER := Color(1.0, 0.48, 0.12)


func _init() -> void:
	skin = Color(0.62, 0.44, 0.15)
	limbs = Color(0.16, 0.115, 0.075)
	horn = Color(0.13, 0.11, 0.11)
	glow = Color(1.0, 0.66, 0.18)
	relief = 0.35
	stoop = 24.0
	size = 0.90
	bulk = 0.90
	wing_span = 0.86
	triangles = 1250


func add_clothes(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.4)
	s.paint(Surface.CLOTH, RAG, 1.8)
	s.skirt(Vector3(0.0, 0.52, 0.0), Vector3(0.0, 0.82, 0.0), 0.205, 0.150, 0.85, Vector2(6.0, 0.050))
	s.stop_moving()


func add_chest(s: Sculpture) -> void:
	s.paint(Surface.FLAME, EMBER)
	s.path([Vector3(-0.05, 1.25, 0.140), Vector3(0.02, 1.15, 0.160), Vector3(-0.02, 1.02, 0.115)], [0.012, 0.022, 0.008])
	s.paint(Surface.BONE, horn)
	for spike in 4:
		var root := Vector3(0.0, 1.32 - 0.12 * spike, -0.12 - 0.012 * spike)
		s.limb(root, root + Vector3(0.0, 0.07, -0.15), 0.032, 0.004)


func get_look() -> Dictionary:
	return {"brightness": 1.55, "rim_strength": 0.8, "rim_color": Color(0.96, 0.62, 0.42), "eye_glow": 1.9}
