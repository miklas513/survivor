extends "res://tools/sculpt/parts/demon.gd"

const STRAP := Color(0.20, 0.15, 0.14)
const IRON := Color(0.36, 0.34, 0.38)


func _init() -> void:
	skin = Color(0.31, 0.18, 0.15)
	limbs = Color(0.19, 0.11, 0.11)
	claws = Color(0.60, 0.53, 0.42)
	horn = Color(0.60, 0.53, 0.42)
	glow = Color(1.0, 0.76, 0.34)
	relief = 0.4
	stoop = 14.0
	size = 1.24
	bulk = 1.5
	triangles = 1500


func add_clothes(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.4)
	s.paint(Surface.CLOTH, STRAP, 1.9)
	s.skirt(Vector3(0.0, 0.42, 0.0), Vector3(0.0, 0.84, 0.0), 0.330, 0.245, 0.85, Vector2(7.0, 0.05))
	s.stop_moving()
	s.paint(Surface.METAL, IRON)
	s.hoop(Vector3(0.0, 0.85, 0.0), Vector2(0.245, 0.200), 0.032)


func add_chest(s: Sculpture) -> void:
	s.paint(Surface.BONE, horn)
	for side in SIDES:
		for spike in 3:
			var root := Vector3((0.20 + 0.075 * spike) * side, 1.40 - 0.05 * spike, -0.10)
			s.limb(root, root + Vector3(0.06 * side, 0.17, -0.08), 0.036, 0.005)


func get_look() -> Dictionary:
	return {"brightness": 1.45, "rim_strength": 0.8, "eye_glow": 1.4}
