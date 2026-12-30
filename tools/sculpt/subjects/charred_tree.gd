extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const CHAR := Color(0.145, 0.130, 0.130)
const ASH := Color(0.42, 0.39, 0.37)
const FIRE := Color(1.0, 0.44, 0.09)
const IRON := Color(0.27, 0.22, 0.20)
const ROOTS := 6
const BRANCHES: Array[Array] = [
	[Vector3(0.02, 1.30, 0.0), Vector3(0.52, 1.72, 0.14), Vector3(0.80, 2.26, 0.06), Vector3(0.74, 2.72, 0.20)],
	[Vector3(-0.02, 1.62, 0.0), Vector3(-0.42, 1.98, 0.16), Vector3(-0.86, 2.14, 0.22), Vector3(-1.10, 2.50, 0.10)],
	[Vector3(0.0, 1.72, -0.04), Vector3(0.10, 2.16, -0.34), Vector3(0.02, 2.62, -0.56), Vector3(0.16, 3.02, -0.60)],
]


func build(s: Sculpture) -> void:
	s.cell = 0.027
	s.triangles = 900
	s.paint(Surface.BARK, CHAR, 0.35)
	s.melt(0.08)
	s.path([Vector3(0.0, 0.0, 0.0), Vector3(-0.06, 0.70, 0.03), Vector3(0.03, 1.30, 0.0), Vector3(-0.04, 1.95, 0.02)], [0.30, 0.22, 0.20, 0.13])
	for root in ROOTS:
		var angle := TAU * root / ROOTS + 0.35 * sin(root * 1.9)
		var way := Vector3(cos(angle), 0.0, sin(angle))
		s.path([way * 0.12 + Vector3.UP * 0.28, way * 0.42 + Vector3.UP * 0.09, way * (0.62 + 0.14 * (root % 2)) - Vector3.UP * 0.02], [0.13, 0.075, 0.020])
	s.melt(0.03)
	for branch in BRANCHES:
		s.path([branch[0], branch[1], branch[2], branch[3]], [0.120, 0.078, 0.048, 0.006])
		s.path([branch[1], (branch[1] as Vector3) + Vector3(0.10, 0.34, 0.20)], [0.055, 0.006])
	s.melt(0.0)
	for splinter in 5:
		var across := Vector3(0.10 * cos(splinter * 1.3), 1.88, 0.10 * sin(splinter * 1.3))
		s.limb(across, across + Vector3(0.02 * splinter - 0.04, 0.30 + 0.09 * (splinter % 3), 0.0), 0.055, 0.004)
	_add_fire(s)
	_add_ash(s)
	s.paint(Surface.METAL, IRON)
	for turn in 2:
		s.hoop(Vector3(-0.045 + 0.03 * turn, 0.76 + 0.17 * turn, 0.025), Vector2(0.250, 0.250), 0.032, Vector3(9.0, 40.0 * turn, -8.0))
	for link in 4:
		s.hoop(Vector3(0.21 + 0.02 * link, 0.70 - 0.12 * link, 0.13), Vector2(0.062, 0.062), 0.022, Vector3(90.0, 90.0 * (link % 2), 0.0))


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.45, "rim_color": Color(0.80, 0.58, 0.44)}


func _add_fire(s: Sculpture) -> void:
	s.melt(0.03)
	s.paint(Surface.VOID, Color(0.03, 0.015, 0.01))
	s.carve(func() -> void:
		s.path([Vector3(-0.02, 0.24, 0.28), Vector3(-0.07, 0.62, 0.25), Vector3(0.0, 1.12, 0.22)], [0.050, 0.092, 0.030])
	)
	s.melt(0.0)
	s.paint(Surface.FLAME, FIRE)
	s.path([Vector3(-0.02, 0.24, 0.20), Vector3(-0.07, 0.62, 0.15), Vector3(0.0, 1.10, 0.12)], [0.050, 0.090, 0.030])


func _add_ash(s: Sculpture) -> void:
	s.paint(Surface.STONE, ASH, 0.3)
	for branch in BRANCHES:
		var from: Vector3 = branch[1]
		var to: Vector3 = branch[2]
		s.limb(from + Vector3.UP * 0.040, to + Vector3.UP * 0.022, 0.056, 0.034, 0.7)
