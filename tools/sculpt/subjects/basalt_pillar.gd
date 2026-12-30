extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const BASALT := Color(0.195, 0.183, 0.183)
const FRESH := Color(0.270, 0.250, 0.245)
const ASH := Color(0.38, 0.345, 0.325)
const FIRE := Color(1.0, 0.42, 0.08)
const IRON := Color(0.24, 0.20, 0.19)
const BONE := Color(0.62, 0.55, 0.42)
const HALF_CELLS := 2
const SPACING := 0.500
const SIDE_LENGTH := 0.285
const REACH := 1.30
const HEXAGON_SIDES := 3
const CHAIN_LINKS := 9


func build(s: Sculpture) -> void:
	s.cell = 0.032
	s.triangles = 1300
	s.texture_size = 512
	s.paint(Surface.FLAME, FIRE)
	s.egg(Vector3(0.0, 0.0, 0.0), Vector3(1.12, 0.13, 1.12))
	for row in range(-HALF_CELLS, HALF_CELLS + 1):
		for column in range(-HALF_CELLS, HALF_CELLS + 1):
			var spot := Vector3((column + 0.5 * row) * SPACING, 0.0, row * SPACING * 0.866)
			if spot.length() < REACH:
				_add_column(s, spot, row * 7 + column * 3 + 20)
	_add_chain(s)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.25, "rim_color": Color(0.80, 0.58, 0.44)}


func _add_column(s: Sculpture, spot: Vector3, number: int) -> void:
	var chance := fposmod(sin(number * 12.9898) * 43758.5453, 1.0)
	var share := spot.length() / REACH
	var tall := lerpf(2.55, 0.55, share * share) * (0.80 + 0.40 * chance)
	var lean := Vector3(spot.z * 5.0, 0.0, -spot.x * 5.0)
	s.paint(Surface.CRAG, BASALT.lerp(FRESH, chance), 0.8)
	_add_hexagon(s, spot + Vector3.UP * tall * 0.5, tall, SIDE_LENGTH, lean)
	s.paint(Surface.STONE, ASH.darkened(0.25 * chance), 0.3)
	_add_hexagon(s, spot * 1.02 + Vector3.UP * (tall - 0.005), 0.035, SIDE_LENGTH * 0.93, lean + Vector3(6.0 * (chance - 0.5), 0.0, 0.0))


func _add_hexagon(s: Sculpture, middle: Vector3, tall: float, wide: float, lean: Vector3) -> void:
	for turn in HEXAGON_SIDES:
		s.block(middle, Vector3(wide, tall, wide * 1.732), lean + Vector3(0.0, 60.0 * turn + 30.0, 0.0), 0.97, 0.006)


func _add_chain(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	for link in CHAIN_LINKS:
		var share := link / float(CHAIN_LINKS - 1)
		var spot := Vector3(lerpf(-0.62, 0.70, share), 1.42 - 0.55 * sin(share * PI) - 0.25 * share, 0.86 + 0.18 * sin(share * PI))
		s.hoop(spot, Vector2(0.095, 0.095), 0.030, Vector3(90.0 * (link % 2), 0.0, 60.0 - 100.0 * share))
	s.paint(Surface.BONE, BONE)
	s.melt(0.02)
	s.egg(Vector3(0.05, 0.66, 1.06), Vector3(0.125, 0.135, 0.140))
	s.egg(Vector3(0.05, 0.53, 1.12), Vector3(0.080, 0.075, 0.085))
	s.melt(0.004)
	s.paint(Surface.VOID, Color(0.02, 0.015, 0.015))
	s.carve(func() -> void:
		for side in Sculpture.SIDES:
			s.egg(Vector3(0.05 + 0.052 * side, 0.655, 1.185), Vector3(0.036, 0.038, 0.050))
	)
	s.melt(0.0)
