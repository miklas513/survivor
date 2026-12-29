extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const STONE := Color(0.72, 0.70, 0.68)


func build(s: Sculpture) -> void:
	s.cell = 0.016
	s.triangles = 44
	s.texture_size = 64
	s.paint(Sculpture.Surface.STONE, STONE, 0.6)
	s.block(Vector3.ZERO, Vector3(0.24, 0.17, 0.20), Vector3(8.0, 20.0, 5.0), 0.8, 0.01)
