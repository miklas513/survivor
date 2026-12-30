extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const STONE := Color(0.42, 0.375, 0.310)
const DARK := Color(0.27, 0.235, 0.195)
const PAINTED := Color(0.150, 0.185, 0.225)
const RED := Color(0.33, 0.165, 0.115)
const SAND := Color(0.135, 0.110, 0.085)
const RIBS := 14


func build(s: Sculpture) -> void:
	s.cell = 0.026
	s.triangles = 950
	s.texture_size = 512
	s.paint(Surface.STONE, DARK, 0.35)
	s.limb(Vector3(0.0, 0.06, 0.0), Vector3(0.0, 0.20, 0.0), 0.80, 0.76)
	_add_shaft(s, Vector3(0.0, 0.20, 0.0), 0.74, 0.0)
	_add_shaft(s, Vector3(0.05, 0.94, -0.03), 1.10, 0.10)
	s.paint(Surface.STONE, RED, 0.3)
	s.hoop(Vector3(0.05, 1.42, -0.03), Vector2(0.565, 0.565), 0.040)
	s.paint(Surface.STONE, PAINTED, 0.3)
	s.hoop(Vector3(0.05, 1.31, -0.03), Vector2(0.565, 0.565), 0.040)
	s.paint(Surface.STONE, DARK, 0.4)
	s.carve(func() -> void:
		s.block(Vector3(0.0, 2.34, 0.0), Vector3(1.60, 0.70, 1.60), Vector3(7.0, 0.0, -9.0))
		s.block(Vector3(0.46, 2.00, 0.20), Vector3(0.95, 0.62, 1.0), Vector3(16.0, 32.0, 30.0))
		s.block(Vector3(-0.38, 2.30, -0.26), Vector3(0.70, 0.42, 0.80), Vector3(-18.0, 10.0, -20.0))
		s.block(Vector3(-0.50, 0.86, 0.38), Vector3(0.42, 0.30, 0.40), Vector3(20.0, 40.0, 10.0))
	)
	s.paint(Surface.CRAG, STONE)
	s.boulder(Vector3(0.70, 0.18, 0.44), Vector3(0.52, 0.40, 0.42), Vector3(16.0, 30.0, 22.0))
	s.boulder(Vector3(-0.62, 0.14, 0.62), Vector3(0.34, 0.26, 0.30), Vector3(6.0, 70.0, -14.0))
	s.paint(Surface.CRAG, DARK)
	s.boulder(Vector3(0.34, 0.12, 0.80), Vector3(0.28, 0.22, 0.24), Vector3(10.0, 15.0, 9.0))
	s.paint(Surface.SNOW, SAND, 0.4)
	s.melt(0.08)
	s.egg(Vector3(-0.42, 0.02, -0.50), Vector3(0.58, 0.24, 0.48))
	s.egg(Vector3(0.10, -0.02, 0.10), Vector3(0.92, 0.10, 0.88))
	s.melt(0.0)


func _add_shaft(s: Sculpture, foot: Vector3, tall: float, turn: float) -> void:
	s.paint(Surface.STONE, STONE, 0.35)
	s.block(foot + Vector3.UP * tall * 0.5, Vector3(0.80, tall, 0.80), Vector3(0.0, 20.0, 0.0), 1.0, 0.02)
	s.block(foot + Vector3.UP * tall * 0.5, Vector3(0.80, tall, 0.80), Vector3(0.0, 65.0, 0.0), 1.0, 0.02)
	for rib in RIBS:
		var angle := turn + TAU * rib / RIBS
		var out := foot + Vector3(cos(angle), 0.0, sin(angle)) * 0.490
		s.paint(Surface.STONE, STONE if rib % 3 != 0 else STONE.darkened(0.14), 0.35)
		s.limb(out + Vector3.UP * 0.03, out + Vector3.UP * (tall - 0.03), 0.092, 0.092)


func get_shader() -> String:
	return "scenery_sculpted"
