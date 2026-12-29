extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const IRON := Color(0.24, 0.21, 0.22)
const EDGE := Color(0.62, 0.58, 0.58)
const EMBER := Color(1.0, 0.22, 0.06)
const STONE := Color(0.22, 0.20, 0.21)
const SIDE_SPIKES := 5


func build(s: Sculpture) -> void:
	s.cell = 0.014
	s.triangles = 260
	s.texture_size = 128
	s.paint(Surface.METAL, IRON)
	s.limb(Vector3(0.0, -0.05, 0.0), Vector3(0.02, 0.75, 0.01), 0.085, 0.048)
	s.paint(Surface.METAL, EDGE)
	s.limb(Vector3(0.02, 0.74, 0.01), Vector3(0.03, 1.20, 0.02), 0.048, 0.006)
	for spike in SIDE_SPIKES:
		var angle := TAU * spike / SIDE_SPIKES
		var out := Vector3(cos(angle), 0.0, sin(angle))
		s.paint(Surface.METAL, IRON)
		s.limb(out * 0.06, out * 0.20 + Vector3.UP * (0.34 + 0.12 * (spike % 3)), 0.045, 0.006)
		s.paint(Surface.STONE, STONE)
		s.block(out * 0.17 + Vector3.UP * 0.03, Vector3(0.13, 0.09, 0.10), Vector3(20.0, rad_to_deg(-angle), 14.0))
	s.paint(Surface.GLOW, EMBER)
	s.egg(Vector3(0.0, 0.02, 0.0), Vector3(0.14, 0.055, 0.14))
