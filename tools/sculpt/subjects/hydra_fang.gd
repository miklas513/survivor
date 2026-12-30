extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const FANG := Color(0.66, 0.57, 0.38)
const GUM := Color(0.20, 0.13, 0.08)
const VENOM := Color(0.62, 1.0, 0.16)
const SIDE_FANGS := 4


func build(s: Sculpture) -> void:
	s.cell = 0.014
	s.triangles = 260
	s.texture_size = 128
	s.paint(Surface.BONE, FANG)
	s.melt(0.008)
	s.path([Vector3(0.0, -0.05, 0.0), Vector3(0.03, 0.45, 0.02), Vector3(-0.02, 0.86, 0.05), Vector3(-0.12, 1.20, 0.10)], [0.135, 0.110, 0.066, 0.004])
	for fang in SIDE_FANGS:
		var angle := TAU * fang / SIDE_FANGS + 0.5
		var out := Vector3(cos(angle), 0.0, sin(angle))
		var tall := 0.38 + 0.16 * (fang % 2)
		s.paint(Surface.BONE, FANG.darkened(0.18 * (fang % 2)))
		s.path([out * 0.14, out * 0.25 + Vector3.UP * tall * 0.6, out * 0.20 + Vector3.UP * tall], [0.066, 0.046, 0.004])
		s.paint(Surface.STONE, GUM, 0.3)
		s.egg(out.rotated(Vector3.UP, 0.7) * 0.17, Vector3(0.130, 0.075, 0.115))
	s.melt(0.0)
	s.paint(Surface.GLOW, VENOM)
	s.path([Vector3(0.115, 0.30, 0.050), Vector3(0.095, 0.50, 0.070), Vector3(0.030, 0.78, 0.085)], [0.026, 0.020, 0.004])
	s.path([Vector3(-0.080, 0.22, 0.085), Vector3(-0.060, 0.42, 0.085), Vector3(-0.045, 0.60, 0.090)], [0.024, 0.018, 0.004])


func get_look() -> Dictionary:
	return {"brightness": 1.7, "rim_strength": 0.9, "rim_color": Color(0.72, 0.84, 0.44), "eye_glow": 1.6}
