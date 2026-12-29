extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const IRON := Color(0.30, 0.26, 0.23)
const EDGE := Color(0.56, 0.53, 0.48)
const WOOD := Color(0.36, 0.24, 0.14)
const LAMP := Color(1.0, 0.62, 0.20)
const STONE := Color(0.32, 0.25, 0.19)
const BARS := 5


func build(s: Sculpture) -> void:
	s.cell = 0.0125
	s.triangles = 800
	s.paint(Surface.STONE, STONE, 0.35)
	for stone in 6:
		var way := Vector3(cos(stone * 1.1), 0.0, sin(stone * 1.1)) * (0.22 + 0.10 * (stone % 2))
		s.block(way + Vector3.UP * 0.05, Vector3(0.22, 0.14, 0.18), Vector3(12.0 * sin(stone * 2.0), stone * 50.0, 8.0), 0.8, 0.02)
	s.paint(Surface.METAL, IRON)
	s.limb(Vector3(0.0, 0.10, 0.0), Vector3(0.0, 0.17, 0.0), 0.125, 0.110)
	s.limb(Vector3(0.0, 0.40, 0.0), Vector3(0.0, 0.50, 0.0), 0.115, 0.035)
	for bar in BARS:
		var way := Vector3(cos(TAU * bar / BARS), 0.0, sin(TAU * bar / BARS)) * 0.100
		s.limb(way + Vector3.UP * 0.15, way + Vector3.UP * 0.42, 0.013, 0.013)
	s.hoop(Vector3(0.0, 0.545, 0.0), Vector2(0.060, 0.060), 0.013, Vector3(90.0, 0.0, 0.0))
	s.paint(Surface.GLOW, LAMP)
	s.egg(Vector3(0.0, 0.27, 0.0), Vector3(0.055, 0.090, 0.055))
	s.paint(Surface.BARK, WOOD)
	s.limb(Vector3(-0.55, 0.035, 0.42), Vector3(0.40, 0.050, 0.62), 0.026, 0.030)
	s.paint(Surface.METAL, EDGE)
	s.path([Vector3(0.24, 0.030, 0.92), Vector3(0.36, 0.055, 0.76), Vector3(0.40, 0.065, 0.62), Vector3(0.42, 0.055, 0.46), Vector3(0.36, 0.030, 0.30)], [0.006, 0.026, 0.036, 0.026, 0.006])


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.4, "eye_glow": 1.8}
