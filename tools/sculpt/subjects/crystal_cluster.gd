extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Mineral := preload("res://tools/sculpt/parts/mineral.gd")
const Surface := Sculpture.Surface
const GLASS := Color(0.080, 0.295, 0.430)
const ROCK := Color(0.34, 0.27, 0.20)
const GLOW := Color(0.45, 0.90, 1.0)
const STONES := 9
const SPIRES: Array[Array] = [
	[Vector3(0.02, 0.22, -0.04), Vector3(0.14, 1.62, -0.10), 0.44, false],
	[Vector3(-0.27, 0.18, 0.08), Vector3(-0.32, 0.92, 0.10), 0.32, false],
	[Vector3(0.31, 0.16, 0.05), Vector3(0.36, 0.62, 0.10), 0.34, true],
	[Vector3(0.05, 0.14, 0.32), Vector3(0.05, 0.56, 0.34), 0.27, false],
	[Vector3(-0.08, 0.16, -0.32), Vector3(-0.20, 0.80, -0.26), 0.28, true],
]


func build(s: Sculpture) -> void:
	s.cell = 0.020
	s.triangles = 650
	for spire in SPIRES:
		Mineral.add_growth(s, spire[0], spire[1], spire[2], GLASS, ROCK, 1, spire[3])
	s.paint(Surface.GLOW, GLOW)
	s.path([Vector3(0.10, 0.34, 0.20), Vector3(0.12, 0.56, 0.17)], [0.022, 0.006])
	s.paint(Surface.CRAG, ROCK)
	for stone in STONES:
		var way := Vector3(cos(stone * 0.7), 0.0, sin(stone * 0.7)) * (0.42 + 0.11 * (stone % 2))
		s.boulder(way + Vector3.UP * 0.09, Vector3(0.36, 0.26, 0.30), Vector3(16.0 * sin(stone * 2.0), stone * 50.0, 12.0), 0.8)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.6, "rim_strength": 0.7, "rim_color": Color(0.58, 0.68, 0.76), "eye_glow": 1.4}
