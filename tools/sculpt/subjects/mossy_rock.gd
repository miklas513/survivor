extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const ROCK := Color(0.35, 0.36, 0.33)
const DARK_ROCK := Color(0.23, 0.24, 0.23)
const PALE_ROCK := Color(0.47, 0.47, 0.41)
const CROSS := Color(0.62, 0.61, 0.53)
const MOSS := Color(0.19, 0.22, 0.08)
const ROOT := Color(0.24, 0.19, 0.14)
const BONE := Color(0.70, 0.63, 0.47)
const HOLLOW := Color(0.02, 0.02, 0.015)
const LAYERS := 4
const LUMPS := 7


func build(s: Sculpture) -> void:
	s.cell = 0.034
	s.triangles = 1250
	s.texture_size = 512
	for layer in LAYERS:
		var wide := 1.34 - 0.17 * layer + 0.08 * sin(layer * 2.1)
		for lump in LUMPS:
			var angle := TAU * lump / LUMPS + layer * 0.55
			var out := Vector3(cos(angle), 0.0, sin(angle)) * wide * 0.62
			s.paint(Surface.CRAG, [DARK_ROCK, ROCK, PALE_ROCK][(lump + layer) % 3], 1.0 if lump % 3 != 0 else 1.7)
			s.boulder(out + Vector3.UP * (0.18 + 0.40 * layer), Vector3(0.86, 0.46 + 0.12 * sin(lump * 1.7 + layer), 0.82), Vector3(16.0 * sin(lump * 2.3 + layer), lump * 51.0 + layer * 23.0, 14.0 * cos(lump * 1.9 + layer)), 0.86)
	_add_cross(s)
	_add_tomb(s)
	_add_roots(s)


func _add_cross(s: Sculpture) -> void:
	s.paint(Surface.STONE, CROSS, 0.6)
	var foot := Vector3(-0.10, 1.45, -0.05)
	var up := Vector3(0.24, 0.84, -0.48).normalized()
	var across := up.cross(Vector3(0.0, 0.5, 0.87)).normalized()
	s.place(Transform3D(Basis(across, up, across.cross(up)).scaled(Vector3.ONE * 1.3), foot))
	s.block(Vector3(0.0, 0.62, 0.0), Vector3(0.25, 1.30, 0.17), Vector3.ZERO, 0.82, 0.02)
	s.block(Vector3(0.0, 0.88, 0.0), Vector3(0.86, 0.22, 0.16), Vector3.ZERO, 1.0, 0.02)
	s.hoop(Vector3(0.0, 0.88, 0.0), Vector2(0.300, 0.300), 0.055, Vector3(90.0, 0.0, 0.0))
	s.paint(Surface.MOSS, MOSS, 1.6)
	s.path([Vector3(0.36, 0.97, 0.08), Vector3(0.40, 0.72, 0.11), Vector3(0.38, 0.44, 0.08)], [0.075, 0.055, 0.010], 0.45)
	s.path([Vector3(-0.30, 0.98, 0.09), Vector3(-0.32, 0.78, 0.12), Vector3(-0.31, 0.60, 0.10)], [0.065, 0.048, 0.010], 0.45)
	s.reset_place()


func _add_tomb(s: Sculpture) -> void:
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.block(Vector3(0.22, 0.42, 1.30), Vector3(0.62, 0.72, 0.70), Vector3(0.0, 0.0, 3.0), 0.86, 0.05)
	)
	s.paint(Surface.STONE, CROSS.darkened(0.12), 0.6)
	for side in SIDES:
		s.block(Vector3(0.22 + 0.42 * side, 0.42, 1.22), Vector3(0.18, 0.92, 0.24), Vector3(0.0, 0.0, 3.0 * side), 0.94, 0.02)
	s.block(Vector3(0.22, 0.92, 1.20), Vector3(1.16, 0.18, 0.34), Vector3(6.0, 0.0, -5.0), 1.0, 0.02)
	s.paint(Surface.BONE, BONE)
	s.melt(0.015)
	s.egg(Vector3(0.22, 0.22, 1.16), Vector3(0.130, 0.130, 0.140))
	s.egg(Vector3(0.22, 0.12, 1.24), Vector3(0.080, 0.070, 0.070))
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.22 + 0.055 * side, 0.225, 1.290), Vector3.ONE * 0.042)
	)


func _add_roots(s: Sculpture) -> void:
	s.paint(Surface.MOSS, MOSS, 1.8)
	s.melt(0.05)
	for pad: Vector4 in [Vector4(0.55, 1.66, -0.35, 0.36), Vector4(-0.62, 1.60, 0.30, 0.34), Vector4(-0.40, 1.62, -0.62, 0.28)]:
		s.egg(Vector3(pad.x, pad.y, pad.z), Vector3(pad.w, 0.085, pad.w * 0.8), Vector3(8.0, 40.0, -8.0))
	s.melt(0.02)
	for strand: Array in [[Vector3(-1.02, 1.40, 0.34), 0.80], [Vector3(0.98, 1.36, -0.30), 0.72], [Vector3(-0.60, 1.36, 0.98), 0.70], [Vector3(0.10, 1.40, -1.08), 0.86]]:
		var root: Vector3 = strand[0]
		var length: float = strand[1]
		s.path([root * Vector3(0.82, 1.0, 0.82) + Vector3.UP * 0.14, root, root + Vector3(root.x * 0.10, -length, root.z * 0.10)], [0.12, 0.11, 0.015], 0.4, Vector3(root.x, 0.0, root.z))
	s.melt(0.0)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.4, "rim_strength": 0.6, "rim_color": Color(0.70, 0.74, 0.54)}
