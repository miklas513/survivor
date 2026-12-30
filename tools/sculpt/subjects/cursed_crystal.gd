extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SHARD := Color(0.56, 0.20, 0.74)
const BONE := Color(0.80, 0.72, 0.54)
const FINGERS := 4


func build(s: Sculpture) -> void:
	s.cell = 0.012
	s.triangles = 420
	s.paint(Surface.MINERAL, SHARD)
	s.spar(Vector3(0.0, -0.36, 0.0), Vector3(0.03, 0.58, 0.02), 0.34, 0.30, 0.36)
	s.spar(Vector3(0.06, -0.22, 0.03), Vector3(0.28, 0.26, 0.10), 0.19, 0.16, 0.36, true)
	s.spar(Vector3(-0.05, -0.24, -0.02), Vector3(-0.25, 0.34, -0.08), 0.17, 0.15, 0.36)
	s.paint(Surface.BONE, BONE)
	s.melt(0.012)
	s.egg(Vector3(0.0, -0.36, 0.0), Vector3(0.110, 0.085, 0.100))
	s.limb(Vector3(0.0, -0.38, 0.0), Vector3(0.02, -0.60, 0.0), 0.050, 0.036)
	for finger in FINGERS:
		var angle := TAU * finger / FINGERS + 0.4
		var out := Vector3(sin(angle), 0.0, cos(angle))
		s.path([out * 0.08 + Vector3.DOWN * 0.38, out * 0.235 + Vector3.DOWN * 0.22, out * 0.215 + Vector3.UP * 0.02], [0.038, 0.032, 0.008])


func get_look() -> Dictionary:
	return {"brightness": 2.3, "rim_strength": 1.3, "rim_color": Color(0.80, 0.55, 1.0), "eye_glow": 2.6}
