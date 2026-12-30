extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const CRUST := Color(0.165, 0.150, 0.155)
const FRESH := Color(0.245, 0.225, 0.230)
const ASH := Color(0.44, 0.41, 0.39)
const FIRE := Color(1.0, 0.50, 0.10)
const RIM_STONES := 13
const FLOWS := 3


func build(s: Sculpture) -> void:
	s.cell = 0.032
	s.triangles = 1200
	s.texture_size = 512
	s.paint(Surface.CRAG, CRUST)
	s.melt(0.05)
	s.limb(Vector3(0.0, 0.10, 0.0), Vector3(0.03, 0.80, 0.0), 1.26, 0.66)
	s.melt(0.03)
	for stone in RIM_STONES:
		_add_rim_stone(s, stone)
	s.paint(Surface.VOID, Color(0.05, 0.02, 0.015))
	s.carve(func() -> void:
		s.limb(Vector3(0.03, 0.80, 0.0), Vector3(0.03, 1.70, 0.0), 0.56, 0.80)
	)
	s.melt(0.0)
	s.paint(Surface.FLAME, FIRE)
	s.egg(Vector3(0.03, 0.62, 0.0), Vector3(0.62, 0.20, 0.62))
	for flow in FLOWS:
		var angle := TAU * flow / FLOWS + 0.9
		var way := Vector3(cos(angle), 0.0, sin(angle))
		s.path([way * 0.62 + Vector3.UP * 0.98, way * 0.98 + Vector3.UP * 0.58, way * 1.20 + Vector3.UP * 0.30, way * 1.40 + Vector3.UP * 0.02], [0.060, 0.075, 0.055, 0.070])


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.45, "rim_color": Color(0.80, 0.58, 0.44)}


func _add_rim_stone(s: Sculpture, stone: int) -> void:
	var angle := TAU * stone / RIM_STONES
	var way := Vector3(cos(angle), 0.0, sin(angle))
	var chance := fposmod(sin(stone * 78.233) * 43758.5453, 1.0)
	s.paint(Surface.CRAG, CRUST.lerp(FRESH, chance))
	s.boulder(way * 0.76 + Vector3.UP * (0.82 + 0.14 * chance), Vector3(0.42, 0.50 + 0.30 * chance, 0.36), Vector3(way.z * -20.0, -rad_to_deg(angle), way.x * 20.0), 0.6)
	s.boulder(way.rotated(Vector3.UP, 0.24) * 1.16 + Vector3.UP * 0.20, Vector3(0.50, 0.46 + 0.20 * chance, 0.42), Vector3(10.0, 47.0 * stone, 12.0), 0.7)
	s.paint(Surface.STONE, ASH, 0.3)
	s.boulder(way.rotated(Vector3.UP, 0.24) * 1.12 + Vector3.UP * (0.42 + 0.08 * chance), Vector3(0.30, 0.07, 0.26), Vector3(way.z * 24.0, 47.0 * stone, way.x * -24.0), 0.7)
