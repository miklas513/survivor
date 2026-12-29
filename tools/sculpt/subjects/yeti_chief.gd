extends "res://tools/sculpt/parts/yeti.gd"

const Mineral := preload("res://tools/sculpt/parts/mineral.gd")
const ICE := Color(0.10, 0.24, 0.33)
const ROCK := Color(0.24, 0.24, 0.26)
const BANNER := Color(0.30, 0.07, 0.06)
const STRAP := Color(0.20, 0.14, 0.10)
const STEEL := Color(0.42, 0.43, 0.46)
const WOOD := Color(0.30, 0.22, 0.15)
const SKULLS: Array[Vector3] = [Vector3(-0.170, 1.115, 0.235), Vector3(-0.060, 1.050, 0.262), Vector3(0.065, 1.055, 0.260), Vector3(0.175, 1.125, 0.232)]


func _init() -> void:
	fur = Color(0.40, 0.38, 0.37)
	under_fur = Color(0.21, 0.18, 0.17)
	back_fur = Color(0.55, 0.54, 0.52)
	skin = Color(0.20, 0.17, 0.18)
	horn = Color(0.46, 0.39, 0.29)
	glow = Color(1.0, 0.42, 0.16)
	size = 1.74
	triangles = 2400
	horn_length = 1.75


func build(s: Sculpture) -> void:
	super(s)
	s.texture_size = 512


func add_clothes(s: Sculpture) -> void:
	_add_banner(s)
	s.paint(Surface.LEATHER, STRAP)
	s.path([Vector3(-0.250, 1.330, 0.140), Vector3(-0.170, 1.160, 0.215), Vector3(0.0, 1.095, 0.240), Vector3(0.170, 1.165, 0.215), Vector3(0.250, 1.340, 0.140)], [0.020, 0.020, 0.020, 0.020, 0.020])
	for skull in SKULLS:
		_add_skull(s, skull)
	for shard: Array in [
		[Vector3(0.10, 1.54, -0.20), Vector3(0.16, 0.44, -0.20), 0.120, false],
		[Vector3(-0.13, 1.52, -0.21), Vector3(-0.22, 0.32, -0.20), 0.110, true],
		[Vector3(-0.02, 1.34, -0.25), Vector3(-0.03, 0.26, -0.28), 0.100, false],
	]:
		Mineral.add_growth(s, shard[0], shard[1], shard[2], ICE, ROCK, 1, shard[3])
	s.paint(Surface.METAL, STEEL)
	s.blade(Vector3(0.250, 1.420, -0.160), Vector3(0.330, 1.880, -0.330), 0.062, 0.022, Vector3(0.4, 0.0, 1.0), 0.0)
	s.limb(Vector3(0.265, 1.900, -0.345), Vector3(0.400, 1.870, -0.325), 0.017, 0.017)
	s.paint(Surface.LEATHER, STRAP)
	s.limb(Vector3(0.332, 1.885, -0.335), Vector3(0.352, 1.985, -0.375), 0.019, 0.022)


func add_forearm(s: Sculpture, side: float) -> void:
	s.paint(Surface.LEATHER, STRAP)
	for wrap in 3:
		var place := Vector3(0.558 * side, 0.880, 0.018).lerp(Vector3(0.548 * side, 0.680, 0.112), wrap / 2.0)
		s.hoop(place, Vector2(0.092, 0.092), 0.020, Vector3(-24.0, 0.0, 6.0 * side))
	s.paint(Surface.BONE, TOOTH)
	for spike in 2:
		var root := Vector3(0.620 * side, 0.850 - 0.120 * spike, 0.030 + 0.060 * spike)
		s.limb(root, root + Vector3(0.110 * side, 0.050, 0.0), 0.024, 0.003)


func _add_banner(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.24)
	s.paint(Surface.CLOTH, BANNER, 1.9)
	for side in SIDES:
		var depth := 0.225 * side - 0.015
		s.path([Vector3(0.0, 0.880, depth), Vector3(0.02, 0.620, depth * 1.12), Vector3(-0.03, 0.300, depth * 1.05)], [0.125, 0.135, 0.050], 0.14, Vector3.BACK)
	s.stop_moving()
	s.paint(Surface.LEATHER, STRAP)
	s.hoop(Vector3(0.0, 0.885, -0.01), Vector2(0.262, 0.222), 0.028)


func _add_skull(s: Sculpture, place: Vector3) -> void:
	s.paint(Surface.BONE, TOOTH)
	s.melt(0.008)
	s.egg(place, Vector3(0.046, 0.048, 0.046))
	s.egg(place + Vector3(0.0, -0.040, 0.012), Vector3(0.030, 0.030, 0.030))
	s.melt(0.003)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(place + Vector3(0.019 * side, -0.004, 0.044), Vector3(0.013, 0.014, 0.018))
	)
	s.melt(0.0)


func get_look() -> Dictionary:
	return {"brightness": 1.55, "rim_strength": 0.9, "rim_color": Color(0.60, 0.68, 0.78), "eye_glow": 1.6}
