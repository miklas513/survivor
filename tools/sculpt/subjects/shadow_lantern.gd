extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const STONE := Color(0.42, 0.41, 0.42)
const IRON := Color(0.30, 0.30, 0.33)
const BONE := Color(0.66, 0.60, 0.48)
const HOLLOW := Color(0.02, 0.02, 0.02)
const SOUL := Color(0.30, 0.86, 0.82)
const BARS := 6


func build(s: Sculpture) -> void:
	s.cell = 0.02
	s.triangles = 1150
	s.paint(Surface.STONE, STONE, 0.45)
	s.block(Vector3(0.0, 0.11, 0.0), Vector3(1.06, 0.24, 1.06), Vector3(0.0, 6.0, 0.0), 0.95, 0.025)
	s.block(Vector3(0.0, 0.31, 0.0), Vector3(0.78, 0.20, 0.78), Vector3(0.0, -4.0, 0.0), 0.92, 0.025)
	s.block(Vector3(0.0, 0.80, 0.0), Vector3(0.46, 0.86, 0.46), Vector3(0.0, 3.0, 0.0), 0.80, 0.03)
	s.block(Vector3(0.0, 1.25, 0.0), Vector3(0.68, 0.13, 0.68), Vector3(0.0, 0.0, 2.0), 1.1, 0.02)
	_add_skull(s)
	_add_cage(s)
	s.paint(Surface.FLAME, SOUL)
	s.melt(0.05)
	s.egg(Vector3(0.0, 1.56, 0.0), Vector3(0.150, 0.170, 0.150))
	s.path([Vector3(0.0, 1.64, 0.0), Vector3(0.03, 1.80, 0.0), Vector3(-0.02, 1.95, 0.02)], [0.115, 0.070, 0.010])
	s.melt(0.0)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.35, "eye_glow": 1.5}


func _add_cage(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	for bar in BARS:
		var way := Vector3(cos(TAU * bar / BARS), 0.0, sin(TAU * bar / BARS))
		s.path([way * 0.25 + Vector3.UP * 1.30, way * 0.30 + Vector3.UP * 1.62, way * 0.22 + Vector3.UP * 1.94, Vector3.UP * 2.12], [0.030, 0.028, 0.028, 0.030])
		s.limb(way * 0.28 + Vector3.UP * 1.90, way * 0.42 + Vector3.UP * 2.10, 0.026, 0.004)
	s.hoop(Vector3(0.0, 1.62, 0.0), Vector2(0.30, 0.30), 0.026)
	s.limb(Vector3(0.0, 2.08, 0.0), Vector3(0.0, 2.42, 0.0), 0.050, 0.005)


func _add_skull(s: Sculpture) -> void:
	s.paint(Surface.BONE, BONE)
	s.melt(0.02)
	s.egg(Vector3(0.0, 0.98, 0.22), Vector3(0.115, 0.115, 0.100))
	s.egg(Vector3(0.0, 0.87, 0.25), Vector3(0.070, 0.070, 0.066))
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.046 * side, 0.965, 0.325), Vector3(0.032, 0.032, 0.050))
	)
	s.melt(0.0)
