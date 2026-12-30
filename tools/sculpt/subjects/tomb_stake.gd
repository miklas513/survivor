extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const STONE := Color(0.185, 0.175, 0.205)
const DUST := Color(0.36, 0.29, 0.21)
const GOLD := Color(0.62, 0.42, 0.14)
const SOUL := Color(0.36, 1.0, 0.82)
const SIDE_STAKES := 4


func build(s: Sculpture) -> void:
	s.cell = 0.014
	s.triangles = 260
	s.texture_size = 128
	s.paint(Surface.CRAG, STONE)
	s.block(Vector3(0.0, 0.42, 0.0), Vector3(0.290, 1.04, 0.290), Vector3(4.0, 20.0, -3.0), 0.62, 0.006)
	s.paint(Surface.METAL, GOLD)
	s.block(Vector3(0.022, 1.150, 0.040), Vector3(0.190, 0.44, 0.190), Vector3(4.0, 20.0, -3.0), 0.04, 0.003)
	for stake in SIDE_STAKES:
		var angle := TAU * stake / SIDE_STAKES + 0.4
		var out := Vector3(cos(angle), 0.0, sin(angle))
		var tall := 0.62 + 0.20 * (stake % 2)
		s.paint(Surface.CRAG, STONE.lightened(0.05))
		s.block(out * 0.215 + Vector3.UP * tall * 0.40, Vector3(0.115, tall, 0.115), Vector3(out.z * 16.0, 30.0 * stake, -out.x * 16.0), 0.12, 0.003)
		s.paint(Surface.CRAG, DUST)
		s.boulder(out.rotated(Vector3.UP, 0.8) * 0.21 + Vector3.UP * 0.03, Vector3(0.16, 0.12, 0.14), Vector3(0.0, 50.0 * stake, 8.0))
	s.paint(Surface.GLOW, SOUL)
	s.block(Vector3(0.006, 0.52, 0.108), Vector3(0.030, 0.34, 0.020), Vector3(4.0, 20.0, -3.0))
	s.block(Vector3(0.116, 0.50, -0.006), Vector3(0.020, 0.30, 0.030), Vector3(4.0, 20.0, -3.0))


func get_look() -> Dictionary:
	return {"brightness": 1.8, "rim_strength": 0.9, "rim_color": Color(0.90, 0.70, 0.46), "eye_glow": 1.5}
