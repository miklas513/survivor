extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const WOOD := Color(0.38, 0.26, 0.16)
const DARK_WOOD := Color(0.24, 0.16, 0.10)
const IRON := Color(0.34, 0.29, 0.26)
const COAL := Color(0.10, 0.09, 0.09)
const ORE := Color(0.10, 0.52, 0.70)
const SLEEPERS := 5
const LUMPS := 13


func build(s: Sculpture) -> void:
	s.cell = 0.019
	s.triangles = 1150
	for sleeper in SLEEPERS:
		s.paint(Surface.BARK, DARK_WOOD, 0.8)
		s.block(Vector3(-1.10 + 0.55 * sleeper, 0.035, 0.03 * sin(sleeper * 2.0)), Vector3(0.19, 0.09, 1.16), Vector3(0.0, 5.0 * sin(sleeper * 3.0), 0.0), 0.94, 0.015)
	for side in SIDES:
		s.paint(Surface.METAL, IRON)
		s.block(Vector3(0.0, 0.105, 0.36 * side), Vector3(2.7, 0.070, 0.070), Vector3.ZERO, 0.8, 0.01)
		for end in SIDES:
			s.hoop(Vector3(0.40 * end, 0.29, 0.38 * side), Vector2(0.150, 0.150), 0.045, Vector3(90.0, 0.0, 0.0))
			s.egg(Vector3(0.40 * end, 0.29, 0.39 * side), Vector3(0.060, 0.060, 0.070))
			for spoke in 2:
				var way := Vector3(cos(spoke * PI * 0.5 + 0.4), sin(spoke * PI * 0.5 + 0.4), 0.0) * 0.14
				s.limb(Vector3(0.40 * end, 0.29, 0.38 * side) - way, Vector3(0.40 * end, 0.29, 0.38 * side) + way, 0.022, 0.022)
	_add_tub(s)
	_add_load(s)


func _add_tub(s: Sculpture) -> void:
	for board in 3:
		var height := 0.52 + 0.17 * board
		var wide := 0.05 * board
		s.paint(Surface.BARK, WOOD, 0.8)
		for side in SIDES:
			s.block(Vector3(0.0, height, (0.335 + wide * 0.6) * side), Vector3(1.10 + wide * 2.0, 0.160, 0.070), Vector3(8.0 * side, 0.0, 1.2 * (board - 1)), 1.0, 0.012)
			s.block(Vector3((0.535 + wide) * side, height, 0.0), Vector3(0.070, 0.160, 0.66 + wide), Vector3(0.0, 0.0, -10.0 * side), 1.0, 0.012)
	s.paint(Surface.VOID, COAL)
	s.block(Vector3(0.0, 0.62, 0.0), Vector3(1.04, 0.46, 0.62), Vector3.ZERO, 1.10)
	s.paint(Surface.METAL, IRON)
	for side in SIDES:
		s.block(Vector3(0.0, 0.42, 0.33 * side), Vector3(1.24, 0.060, 0.080), Vector3.ZERO, 1.0, 0.01)
		s.block(Vector3(0.0, 0.965, 0.415 * side), Vector3(1.42, 0.055, 0.075), Vector3.ZERO, 1.0, 0.01)
		s.block(Vector3(0.68 * side, 0.965, 0.0), Vector3(0.075, 0.055, 0.88), Vector3.ZERO, 1.0, 0.01)
		for strap in SIDES:
			s.block(Vector3(0.36 * strap, 0.69, 0.415 * side), Vector3(0.085, 0.60, 0.030), Vector3(9.0 * side, 0.0, 0.0), 1.0, 0.008)


func _add_load(s: Sculpture) -> void:
	for lump in LUMPS:
		var place := Vector3(0.50 * sin(lump * 2.4), 0.95 + 0.09 * cos(lump * 1.7), 0.26 * cos(lump * 3.9))
		s.paint(Surface.STONE, COAL, 0.35)
		s.block(place, Vector3(0.24, 0.20, 0.22), Vector3(lump * 40.0, lump * 63.0, 20.0), 0.75, 0.02)
	s.paint(Surface.CRYSTAL, ORE)
	for shard: Array in [
		[Vector3(-0.22, 1.00, 0.04), Vector3(-0.12, 0.30, 0.06)], [Vector3(0.18, 1.00, -0.08), Vector3(0.14, 0.24, -0.05)], [Vector3(0.05, 1.00, 0.16), Vector3(0.04, 0.17, 0.12)]
	]:
		s.blade(shard[0], shard[0] + shard[1], 0.150, 0.105, Vector3.BACK, 0.5)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.5, "rim_strength": 0.7}
