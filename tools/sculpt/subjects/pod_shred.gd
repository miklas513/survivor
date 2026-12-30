extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SKIN := Color(0.46, 0.19, 0.29)
const FLESH := Color(0.62, 0.36, 0.28)
const VENOM := Color(0.60, 0.88, 0.16)


func build(s: Sculpture) -> void:
	s.cell = 0.008
	s.triangles = 90
	s.texture_size = 128
	s.paint(Surface.SKIN, SKIN, 0.5)
	s.melt(0.02)
	s.egg(Vector3.ZERO, Vector3(0.150, 0.075, 0.100))
	s.egg(Vector3(0.115, 0.010, 0.040), Vector3(0.080, 0.045, 0.045))
	s.egg(Vector3(-0.105, 0.005, -0.050), Vector3(0.085, 0.045, 0.040))
	s.melt(0.010)
	s.paint(Surface.SKIN, FLESH, 0.4)
	s.carve(func() -> void:
		s.egg(Vector3(0.0, -0.070, 0.0), Vector3(0.190, 0.100, 0.115))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, VENOM)
	s.egg(Vector3(0.03, 0.022, 0.0), Vector3(0.040, 0.012, 0.022))


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 2.0, "rim_strength": 0.6, "rim_color": Color(0.72, 0.90, 0.40), "eye_glow": 1.4}
