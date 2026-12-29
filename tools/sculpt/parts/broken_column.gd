extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SHAFTS := 8
const HEIGHT := 2.05

var stone := Color(0.40, 0.39, 0.42)
var dark := Color(0.28, 0.27, 0.31)


func build(s: Sculpture) -> void:
	s.cell = 0.026
	s.triangles = 900
	s.texture_size = 512
	s.paint(Surface.STONE, dark, 0.58)
	s.block(Vector3(0.0, 0.13, 0.0), Vector3(1.56, 0.28, 1.56), Vector3(0.0, 8.0, 0.0), 0.97, 0.03)
	s.paint(Surface.STONE, stone, 0.58)
	s.hoop(Vector3(0.0, 0.34, 0.0), Vector2(0.60, 0.60), 0.11)
	s.limb(Vector3(0.0, 0.2, 0.0), Vector3(0.0, 0.50, 0.0), 0.62, 0.52)
	s.limb(Vector3(0.0, 0.3, 0.0), Vector3(0.02, HEIGHT - 0.42, 0.0), 0.47, 0.44)
	for shaft in SHAFTS:
		var out := Vector3(cos(TAU * shaft / SHAFTS), 0.0, sin(TAU * shaft / SHAFTS))
		var tall := HEIGHT - 0.32 + 0.28 * sin(shaft * 1.3)
		s.limb(out * 0.45 + Vector3.UP * 0.35, out * 0.42 + Vector3.UP * tall, 0.125, 0.115)
	s.hoop(Vector3(0.0, 1.02, 0.0), Vector2(0.50, 0.50), 0.075)
	s.paint(Surface.STONE, dark, 0.6)
	s.carve(func() -> void:
		s.block(Vector3(0.42, 2.02, 0.22), Vector3(0.9, 0.55, 0.9), Vector3(14.0, 32.0, 28.0))
		s.block(Vector3(-0.34, 2.16, -0.24), Vector3(0.7, 0.42, 0.8), Vector3(-18.0, 10.0, -20.0))
		s.block(Vector3(0.50, 0.92, 0.36), Vector3(0.42, 0.26, 0.42), Vector3(20.0, 40.0, 10.0))
	)
	s.paint(Surface.STONE, stone, 0.58)
	s.block(Vector3(0.62, 0.20, 0.46), Vector3(0.46, 0.34, 0.38), Vector3(16.0, 30.0, 22.0), 0.9, 0.03)
	s.block(Vector3(-0.56, 0.16, 0.62), Vector3(0.30, 0.24, 0.28), Vector3(6.0, 70.0, -14.0), 0.9, 0.03)
	s.block(Vector3(-0.68, 0.15, -0.40), Vector3(0.26, 0.24, 0.32), Vector3(12.0, 15.0, 9.0), 0.9, 0.03)
