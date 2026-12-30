extends "res://tools/sculpt/parts/spider.gd"

const SKULL := Color(0.70, 0.62, 0.46)
const MOSS := Color(0.15, 0.17, 0.07)
const HOLLOW := Color(0.04, 0.03, 0.02)
const SKULL_PLACE := Vector3(0.0, 0.865, -0.360)


func _init() -> void:
	shell = Color(0.58, 0.53, 0.42)
	joint = Color(0.13, 0.11, 0.10)
	marking = Color(0.40, 0.17, 0.08)
	fang = Color(0.10, 0.08, 0.07)
	glow = Color(1.0, 0.60, 0.15)
	triangles = 1400


func add_back(s: Sculpture) -> void:
	s.refine(1.3)
	s.paint(Surface.BONE, SKULL)
	s.melt(0.012)
	s.egg(SKULL_PLACE, Vector3(0.112, 0.100, 0.125))
	s.egg(SKULL_PLACE + Vector3(0.0, -0.040, 0.110), Vector3(0.070, 0.058, 0.060))
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(SKULL_PLACE + Vector3(0.048 * side, 0.030, 0.104), Vector3(0.032, 0.032, 0.036))
		s.egg(SKULL_PLACE + Vector3(0.0, -0.012, 0.160), Vector3(0.014, 0.024, 0.022))
	)
	s.melt(0.0)
	s.refine(1.0)
	s.paint(Surface.MOSS, MOSS, 1.6)
	for strand: Array in [[Vector3(0.20, 0.74, -0.40), Vector3(0.10, -0.34, -0.06)], [Vector3(-0.21, 0.73, -0.34), Vector3(-0.09, -0.36, 0.0)], [Vector3(0.05, 0.76, -0.66), Vector3(0.03, -0.38, -0.12)], [Vector3(-0.12, 0.74, -0.60), Vector3(-0.08, -0.30, -0.10)]]:
		var root: Vector3 = strand[0]
		var way: Vector3 = strand[1]
		s.path([root, root + way * 0.5, root + way], [0.060, 0.042, 0.006], 0.45, Vector3(root.x, 0.0, root.z + 0.4))


func get_look() -> Dictionary:
	return {"brightness": 1.55, "rim_strength": 0.7, "rim_color": Color(0.74, 0.74, 0.56), "eye_glow": 1.6}
