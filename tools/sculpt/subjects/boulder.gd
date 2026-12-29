extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const STONE := Color(0.46, 0.47, 0.48)


func build(s: Sculpture) -> void:
	s.cell = 0.03
	s.triangles = 420
	s.paint(Surface.STONE, STONE, 1.3)
	s.melt(0.05)
	s.block(Vector3(-0.08, 0.27, 0.0), Vector3(0.92, 0.72, 0.74), Vector3(9.0, 20.0, -12.0), 0.68, 0.10)
	s.block(Vector3(0.10, 0.46, -0.10), Vector3(0.56, 0.62, 0.50), Vector3(-14.0, 48.0, 16.0), 0.62, 0.08)
	s.block(Vector3(0.48, 0.13, 0.26), Vector3(0.48, 0.42, 0.46), Vector3(6.0, 35.0, 14.0), 0.72, 0.08)
	s.melt(0.0)
	s.block(Vector3(-0.56, 0.05, 0.32), Vector3(0.30, 0.26, 0.30), Vector3(10.0, 15.0, -8.0), 0.7, 0.06)
	s.block(Vector3(0.12, 0.04, 0.52), Vector3(0.22, 0.18, 0.20), Vector3(0.0, 50.0, 10.0), 0.7, 0.05)
