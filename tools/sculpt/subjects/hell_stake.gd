extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const HORN := Color(0.66, 0.58, 0.44)
const CRUST := Color(0.115, 0.100, 0.105)
const FIRE := Color(1.0, 0.50, 0.12)
const SIDE_HORNS := 4


func build(s: Sculpture) -> void:
	s.cell = 0.014
	s.triangles = 280
	s.texture_size = 128
	s.paint(Surface.BONE, HORN)
	s.path([Vector3(0.0, 0.0, 0.0), Vector3(0.050, 0.500, 0.030), Vector3(0.030, 0.950, 0.050), Vector3(-0.060, 1.420, 0.030)], [0.190, 0.150, 0.095, 0.004])
	for index in SIDE_HORNS:
		var angle := TAU * index / SIDE_HORNS + 0.5
		var out := Vector3(cos(angle), 0.0, sin(angle))
		var tall := 0.58 + 0.20 * (index % 2)
		s.paint(Surface.BONE, HORN.darkened(0.18))
		s.path([out * 0.150, out * 0.300 + Vector3.UP * tall * 0.55, out * 0.290 + Vector3.UP * tall], [0.085, 0.060, 0.004])
		s.paint(Surface.CRAG, CRUST)
		s.boulder(out.rotated(Vector3.UP, 0.75) * 0.240 + Vector3.UP * 0.04, Vector3(0.24, 0.20, 0.20), Vector3(12.0, 50.0 * index, 8.0), 0.6)
	s.paint(Surface.FLAME, FIRE)
	s.egg(Vector3(0.0, 0.03, 0.0), Vector3(0.260, 0.085, 0.260))


func get_look() -> Dictionary:
	return {"brightness": 1.8, "rim_strength": 0.9, "rim_color": Color(1.0, 0.66, 0.40), "eye_glow": 1.5}
