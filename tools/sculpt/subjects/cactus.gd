extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const HIDE := Color(0.150, 0.145, 0.095)
const DRY := Color(0.270, 0.205, 0.130)
const DEAD := Color(0.17, 0.125, 0.095)
const THORN := Color(0.62, 0.52, 0.36)
const SAND := Color(0.135, 0.110, 0.085)
const RIBS := 7
const STEMS: Array[Dictionary] = [
	{"path": [Vector3(0.0, 0.0, 0.0), Vector3(0.10, 0.95, 0.03), Vector3(-0.10, 2.10, 0.10)], "wide": [0.27, 0.25, 0.12], "color": HIDE},
	{"path": [Vector3(0.20, 0.95, 0.0), Vector3(0.62, 1.12, 0.05), Vector3(0.74, 0.40, 0.16)], "wide": [0.14, 0.13, 0.07], "color": DRY},
	{"path": [Vector3(-0.08, 1.05, 0.02), Vector3(-0.46, 1.22, 0.12), Vector3(-0.50, 1.86, 0.10)], "wide": [0.12, 0.13, 0.05], "color": DRY},
	{"path": [Vector3(0.05, 0.60, -0.15), Vector3(0.12, 0.84, -0.50), Vector3(0.10, 1.38, -0.62)], "wide": [0.11, 0.11, 0.04], "color": DEAD},
	{"path": [Vector3(-0.60, 0.08, 0.42), Vector3(-0.30, 0.10, 0.62), Vector3(0.12, 0.07, 0.70)], "wide": [0.09, 0.12, 0.04], "color": DEAD},
]


func build(s: Sculpture) -> void:
	s.cell = 0.021
	s.triangles = 1100
	for stem in STEMS:
		_add_stem(s, stem)
	s.melt(0.0)
	s.paint(Surface.VOID, Color(0.045, 0.030, 0.024))
	s.carve(func() -> void:
		s.egg(Vector3(-0.04, 1.42, 0.26), Vector3(0.12, 0.34, 0.16), Vector3(0.0, 0.0, 12.0))
		s.egg(Vector3(0.10, 0.52, 0.31), Vector3(0.08, 0.10, 0.10))
	)
	s.paint(Surface.SNOW, SAND, 0.4)
	s.egg(Vector3(0.0, -0.02, 0.0), Vector3(0.52, 0.13, 0.48))


func _add_stem(s: Sculpture, stem: Dictionary) -> void:
	var line: Array[Vector3] = []
	line.assign(stem.path)
	var wide: Array[float] = []
	wide.assign(stem.wide)
	var color: Color = stem.color
	s.melt(0.015)
	s.paint(Surface.LEATHER, color.darkened(0.35))
	s.path(line, wide)
	s.paint(Surface.LEATHER, color)
	for rib in RIBS:
		var angle := TAU * rib / RIBS
		var edge: Array[Vector3] = []
		for index in line.size():
			var along := (line[mini(index + 1, 2)] - line[maxi(index - 1, 0)]).normalized()
			var out := along.cross(Vector3(cos(angle), 0.35, sin(angle))).normalized()
			edge.append(line[index] + out * wide[index] * 0.92)
		s.path(edge, [wide[0] * 0.27, wide[1] * 0.27, wide[2] * 0.24])
		s.paint(Surface.BONE, THORN)
		for thorn in 2:
			var place := edge[thorn].lerp(edge[thorn + 1], 0.55)
			s.limb(place, place + (place - line[thorn].lerp(line[thorn + 1], 0.55)).normalized() * 0.21 + Vector3.UP * 0.05, 0.024, 0.004)
		s.paint(Surface.LEATHER, color)


func get_shader() -> String:
	return "scenery_sculpted"
