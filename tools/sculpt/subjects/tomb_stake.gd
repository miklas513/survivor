extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const STONE := Color(0.52, 0.47, 0.39)
const DUST := Color(0.40, 0.33, 0.25)
const GOLD := Color(0.86, 0.62, 0.22)
const SOUL := Color(0.36, 1.0, 0.82)
const SIDE_STAKES := 4
const TILT := Vector3(4.0, 20.0, -3.0)


func build(s: Sculpture) -> void:
	s.cell = 0.015
	s.triangles = 280
	s.texture_size = 128
	s.paint(Surface.STONE, STONE)
	s.block(Vector3(0.0, 0.46, 0.0), Vector3(0.400, 1.10, 0.400), TILT, 0.66, 0.006)
	s.paint(Surface.METAL, GOLD)
	s.block(Vector3(0.026, 1.270, 0.046), Vector3(0.290, 0.62, 0.290), TILT, 0.04, 0.003)
	for stake in SIDE_STAKES:
		var angle := TAU * stake / SIDE_STAKES + 0.4
		var out := Vector3(cos(angle), 0.0, sin(angle))
		var tall := 0.78 + 0.24 * (stake % 2)
		s.paint(Surface.STONE, STONE.lightened(0.08))
		s.block(out * 0.300 + Vector3.UP * tall * 0.40, Vector3(0.170, tall, 0.170), Vector3(out.z * 18.0, 30.0 * stake, -out.x * 18.0), 0.10, 0.003)
		s.paint(Surface.CRAG, DUST)
		s.boulder(out.rotated(Vector3.UP, 0.8) * 0.28 + Vector3.UP * 0.03, Vector3(0.20, 0.14, 0.17), Vector3(0.0, 50.0 * stake, 8.0))
	s.paint(Surface.GLOW, SOUL)
	s.block(Vector3(0.008, 0.56, 0.152), Vector3(0.050, 0.46, 0.024), TILT)
	s.block(Vector3(0.158, 0.54, -0.010), Vector3(0.024, 0.42, 0.050), TILT)


func get_look() -> Dictionary:
	return {"brightness": 2.0, "rim_strength": 1.0, "rim_color": Color(1.0, 0.84, 0.56), "eye_glow": 1.7}
