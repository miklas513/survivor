extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const CHAR := Color(0.165, 0.135, 0.120)
const SPLIT := Color(0.34, 0.24, 0.17)
const IRON := Color(0.36, 0.33, 0.32)
const RUST := Color(0.34, 0.19, 0.12)
const HORN := Color(0.60, 0.52, 0.38)
const FIRE := Color(1.0, 0.46, 0.10)
const LOG_FROM := Vector3(-1.45, 0.20, -0.10)
const LOG_TO := Vector3(0.62, 0.36, 0.10)
const LINKS := 8


func build(s: Sculpture) -> void:
	s.cell = 0.022
	s.triangles = 1000
	s.paint(Surface.BARK, CHAR, 0.35)
	s.limb(LOG_FROM, LOG_TO, 0.200, 0.205)
	s.paint(Surface.BARK, SPLIT, 0.3)
	for splinter in 6:
		var angle := TAU * splinter / 6.0
		var root := LOG_FROM + Vector3(0.05, 0.11 * sin(angle), 0.11 * cos(angle))
		s.limb(root, root + Vector3(-0.30 - 0.12 * (splinter % 3), 0.05 * sin(angle), 0.06 * cos(angle)), 0.080, 0.005)
	s.paint(Surface.METAL, RUST)
	for band in 3:
		s.hoop(LOG_FROM.lerp(LOG_TO, 0.24 + 0.30 * band), Vector2(0.222, 0.222), 0.050, Vector3(0.0, 0.0, 85.0))
	_add_ram(s)
	_add_frame(s)
	_add_chain(s)
	s.paint(Surface.FLAME, FIRE)
	s.path([Vector3(-1.05, 0.40, 0.03), Vector3(-0.72, 0.445, 0.07), Vector3(-0.42, 0.455, 0.03)], [0.020, 0.040, 0.012])


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.45, "rim_color": Color(0.80, 0.58, 0.44)}


func _add_ram(s: Sculpture) -> void:
	s.refine(1.3)
	s.paint(Surface.METAL, IRON)
	s.melt(0.03)
	s.egg(Vector3(0.80, 0.42, 0.11), Vector3(0.30, 0.245, 0.225))
	s.limb(Vector3(0.90, 0.38, 0.115), Vector3(1.24, 0.24, 0.13), 0.170, 0.105)
	s.limb(Vector3(0.92, 0.60, 0.115), Vector3(1.20, 0.38, 0.13), 0.075, 0.050)
	s.melt(0.0)
	s.paint(Surface.VOID, Color(0.02, 0.015, 0.015))
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(1.00, 0.46, 0.115 + 0.135 * side), Vector3(0.060, 0.040, 0.050))
			s.egg(Vector3(1.32, 0.26, 0.13 + 0.050 * side), Vector3(0.040, 0.028, 0.020))
	)
	s.paint(Surface.BONE, HORN)
	s.melt(0.01)
	for side in SIDES:
		s.path(
			[Vector3(0.86, 0.60, 0.11 + 0.13 * side), Vector3(0.68, 0.70, 0.11 + 0.30 * side), Vector3(0.62, 0.50, 0.11 + 0.44 * side), Vector3(0.80, 0.33, 0.11 + 0.46 * side), Vector3(0.98, 0.40, 0.11 + 0.40 * side)],
			[0.085, 0.080, 0.064, 0.044, 0.006]
		)
	s.melt(0.0)
	s.refine(1.0)


func _add_frame(s: Sculpture) -> void:
	s.paint(Surface.BARK, CHAR.lightened(0.05), 0.3)
	for beam: Array in [[Vector3(-0.50, 0.03, -0.80), Vector3(-0.22, 0.66, 0.02)], [Vector3(-0.10, 0.02, 0.86), Vector3(-0.38, 0.62, 0.02)], [Vector3(-1.30, 0.05, 0.62), Vector3(0.36, 0.09, 0.70)]]:
		var from: Vector3 = beam[0]
		var to: Vector3 = beam[1]
		s.spar(from, to, 0.150, 0.130, 0.8)


func _add_chain(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	for link in LINKS:
		var share := link / float(LINKS - 1)
		var spot := Vector3(0.16 + 0.85 * share, 0.055 + 0.42 * maxf(0.0, 1.0 - share * 3.0), 0.30 + 0.42 * share + 0.08 * sin(share * 7.0))
		s.hoop(spot, Vector2(0.072, 0.072), 0.027, Vector3(90.0 * (link % 2), 0.0, 25.0 * link))
