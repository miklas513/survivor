extends "res://tools/sculpt/parts/spider.gd"

const Mineral := preload("res://tools/sculpt/parts/mineral.gd")
const SHARD := Color(0.085, 0.315, 0.450)
const FLESH := Color(0.62, 0.64, 0.66)
const GOLD := Color(0.62, 0.44, 0.18)
const HOLLOW := Color(0.02, 0.02, 0.03)
const HAIR := Color(0.10, 0.12, 0.16)
const SHOULDER := 1.12
const CROWN := 7
const SLABS: Array[Vector3] = [
	Vector3(0.21, 0.74, -0.34), Vector3(-0.22, 0.73, -0.44), Vector3(0.25, 0.62, -0.52), Vector3(-0.26, 0.60, -0.28),
	Vector3(0.17, 0.72, -0.60), Vector3(-0.17, 0.68, -0.66), Vector3(0.26, 0.55, -0.30), Vector3(-0.24, 0.52, -0.54),
	Vector3(0.13, 0.62, 0.08), Vector3(-0.13, 0.62, 0.10),
]


func _init() -> void:
	shell = Color(0.17, 0.21, 0.29)
	joint = Color(0.08, 0.09, 0.13)
	marking = Color(0.15, 0.27, 0.34)
	fang = Color(0.60, 0.54, 0.44)
	glow = Color(0.45, 0.95, 1.0)
	size = 1.9
	triangles = 3300


func build(s: Sculpture) -> void:
	super(s)
	s.texture_size = 512
	_add_broken_shell(s)
	_add_body_of_queen(s)
	_add_head(s)
	for side in SIDES:
		_add_arm(s, side)


func add_back(s: Sculpture) -> void:
	for shard: Array in [
		[Vector3(0.01, 0.76, -0.42), Vector3(0.05, 0.64, -0.28), 0.175, false],
		[Vector3(-0.14, 0.74, -0.32), Vector3(-0.34, 0.42, -0.06), 0.130, false],
		[Vector3(0.15, 0.74, -0.36), Vector3(0.38, 0.30, -0.12), 0.140, true],
		[Vector3(-0.11, 0.72, -0.58), Vector3(-0.20, 0.26, -0.38), 0.120, true],
		[Vector3(0.12, 0.72, -0.58), Vector3(0.20, 0.42, -0.30), 0.115, false],
	]:
		Mineral.add_growth(s, shard[0], shard[1], shard[2], SHARD, joint, 2, shard[3])


func _add_leg(s: Sculpture, pair: int, side: float) -> void:
	super(s, pair, side)
	var turn := 1.0 if pair % 2 == 0 else -1.0
	var ahead: float = [0.95, 0.35, -0.35, -0.95][pair]
	var out := Vector3(cos(ahead) * side, 0.0, sin(ahead))
	var knee := Vector3(0.0, HIP_HEIGHT + 0.36, 0.10) + out * 0.50
	s.swing_from(HIP_HEIGHT, LEG_SWING * side * turn)
	if pair == 0:
		s.strike_with_wing(side)
	s.paint(Surface.CRAG, shell.lightened(0.10))
	s.boulder(knee - out * 0.10 - Vector3.UP * 0.02, Vector3(0.115, 0.075, 0.130), Vector3(20.0 * pair, 60.0 * ahead, 30.0 * side))
	s.paint(Surface.MINERAL, SHARD.darkened(0.12 * pair))
	s.spar(knee - Vector3.UP * 0.03, knee + Vector3.UP * (0.20 + 0.05 * (pair % 2)) + out * 0.09, 0.070, 0.056, 0.4, pair == 1)
	s.spar(knee + out * 0.10 - Vector3.UP * 0.14, knee + out * 0.24 - Vector3.UP * 0.02, 0.050, 0.040, 0.4, pair == 2)
	s.stop_moving()


func _add_broken_shell(s: Sculpture) -> void:
	for slab in SLABS.size():
		var place: Vector3 = SLABS[slab]
		var out := (place - Vector3(0.0, 0.58, -0.40)).normalized()
		s.paint(Surface.CRAG, shell.lightened(0.16) if slab % 3 == 0 else shell)
		s.boulder(place, Vector3(0.200, 0.075, 0.175) * (1.0 - 0.06 * (slab % 4)), Vector3(rad_to_deg(atan2(out.z, out.y)) * 0.8, 37.0 * slab, -rad_to_deg(asin(out.x)) * 0.8))
		if slab % 2 == 1:
			s.paint(Surface.MINERAL, SHARD.darkened(0.08 * (slab % 3)))
			var root := place + out * 0.02 + Vector3(0.05, 0.0, 0.06 * (1.0 if slab % 4 == 1 else -1.0))
			s.spar(root - out * 0.05, root + out * (0.12 + 0.03 * (slab % 3)), 0.075, 0.060, 0.4, slab % 4 == 3)


func _add_body_of_queen(s: Sculpture) -> void:
	s.strike_with([Sculpture.Part.UPPER])
	s.refine(1.2)
	s.melt(0.03)
	s.paint(Surface.SKIN, FLESH, 0.3)
	s.limb(Vector3(0.0, 0.56, 0.18), Vector3(0.0, 0.80, 0.22), 0.110, 0.074)
	s.egg(Vector3(0.0, 0.98, 0.22), Vector3(0.120, 0.130, 0.090))
	s.limb(Vector3(0.0, 1.06, 0.21), Vector3(0.0, 1.23, 0.23), 0.052, 0.038)
	s.melt(0.008)
	s.paint(shell_surface, shell)
	for plate in 3:
		s.hoop(Vector3(0.0, 0.68 + 0.075 * plate, 0.20 + 0.006 * plate), Vector2(0.100 - 0.008 * plate, 0.094 - 0.008 * plate), 0.026)
	for side in SIDES:
		s.egg(Vector3(0.056 * side, 0.985, 0.285), Vector3(0.062, 0.060, 0.046))
		s.egg(Vector3(0.150 * side, SHOULDER, 0.20), Vector3(0.078, 0.050, 0.070), Vector3(0.0, 0.0, -22.0 * side))
	s.melt(0.0)
	s.paint(Surface.MINERAL, SHARD)
	for side in SIDES:
		for spike in 3:
			var root := Vector3((0.07 + 0.045 * spike) * side, SHOULDER + 0.02, 0.15)
			s.spar(root, root + Vector3((0.05 + 0.09 * spike) * side, 0.31 - 0.07 * spike, -0.10), 0.062, 0.042, 0.4)
	s.paint(Surface.GLOW, glow)
	s.egg(Vector3(0.0, 0.90, 0.300), Vector3(0.016, 0.026, 0.012))
	s.refine(1.0)


func _add_head(s: Sculpture) -> void:
	s.refine(1.5)
	s.melt(0.012)
	s.paint(Surface.SKIN, FLESH, 0.15)
	s.egg(Vector3(0.0, 1.315, 0.245), Vector3(0.066, 0.086, 0.076))
	s.limb(Vector3(0.0, 1.290, 0.270), Vector3(0.0, 1.235, 0.288), 0.046, 0.020)
	s.paint(Surface.CLOTH, HAIR, 1.0)
	s.path([Vector3(0.0, 1.37, 0.19), Vector3(0.0, 1.20, 0.12), Vector3(0.0, 0.90, 0.08)], [0.074, 0.074, 0.018], 0.6)
	s.melt(0.003)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.029 * side, 1.318, 0.318), Vector3(0.022, 0.011, 0.022), Vector3(0.0, 0.0, 16.0 * side))
		s.egg(Vector3(0.0, 1.256, 0.312), Vector3(0.020, 0.005, 0.016))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.029 * side, 1.317, 0.300), Vector3(0.014, 0.006, 0.010), Vector3(0.0, 0.0, 16.0 * side))
	s.paint(Surface.METAL, GOLD)
	s.hoop(Vector3(0.0, 1.372, 0.235), Vector2(0.076, 0.084), 0.016, Vector3(-10.0, 0.0, 0.0))
	s.paint(Surface.MINERAL, SHARD)
	for spike in CROWN:
		var angle := PI * (spike / float(CROWN - 1) - 0.5) * 1.5
		var way := Vector3(sin(angle), 0.0, cos(angle) * 0.6)
		var root := Vector3(0.0, 1.375, 0.225) + way * 0.074
		s.spar(root, root + Vector3(way.x * 0.12, 0.25 - 0.09 * absf(sin(angle)), -0.03), 0.040, 0.028, 0.4)
	s.refine(1.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER, 0.22 * side, 0.20)
	s.strike_with_arm(side)
	var elbow := Vector3(0.290 * side, 0.94, 0.12)
	var wrist := Vector3(0.140 * side, 0.96, 0.40)
	s.paint(Surface.SKIN, FLESH, 0.3)
	s.melt(0.014)
	s.limb(Vector3(0.150 * side, SHOULDER - 0.01, 0.20), elbow, 0.040, 0.030)
	s.strike_with_forearm(side)
	s.paint(shell_surface, shell)
	s.limb(elbow, wrist, 0.040, 0.030)
	s.limb(elbow, elbow + Vector3(0.05 * side, 0.02, -0.13), 0.030, 0.004)
	s.melt(0.004)
	s.egg(wrist + Vector3(0.0, 0.0, 0.035), Vector3(0.030, 0.022, 0.040))
	s.melt(0.0)
	s.paint(Surface.MINERAL, SHARD)
	for finger in 4:
		var spread := 0.020 * (finger - 1.5)
		var root := wrist + Vector3(spread, 0.0, 0.060)
		s.spar(root, root + Vector3(spread * 1.6, -0.045, 0.130), 0.028, 0.024, 0.6)
	s.stop_moving()


func get_look() -> Dictionary:
	return {"brightness": 1.8, "rim_strength": 1.1, "rim_color": Color(0.55, 0.78, 0.88), "eye_glow": 1.5}


func get_strikes() -> Dictionary:
	return {
		"size": size,
		"bends_between": Vector2(0.48, 1.60),
		"joints": {
			"arms": Vector3(0.150, SHOULDER, 0.20), "forearms": Vector3(0.290, 0.94, 0.12),
			"front_legs": Vector3(0.10, HIP_HEIGHT, 0.24), "upper": Vector3(0.0, 0.62, 0.18)
		},
		"blow": {
			"wind_up": {"front_legs": Vector3(-52.0, 0.0, 8.0), "arms": Vector3(-105.0, 0.0, 52.0), "forearms": Vector3(-10.0, 0.0, 0.0), "upper": Vector3(-18.0, 0.0, 0.0), "body": Vector4(-9.0, 0.0, 0.26, -0.10)},
			"strike": {"front_legs": Vector3(-15.0, 0.0, 0.0), "arms": Vector3(-20.0, 0.0, -10.0), "forearms": Vector3(30.0, 0.0, 0.0), "upper": Vector3(14.0, 0.0, 0.0), "body": Vector4(3.0, 0.0, -0.12, 0.10)},
		},
		"charge": {
			"wind_up": {"front_legs": Vector3(-6.0, 0.0, 0.0), "arms": Vector3(40.0, 0.0, 34.0), "upper": Vector3(-24.0, 0.0, 0.0), "body": Vector4(-5.0, 0.0, -0.10, -0.20)},
			"strike": {"front_legs": Vector3(-12.0, 0.0, 0.0), "arms": Vector3(-55.0, 0.0, 6.0), "forearms": Vector3(30.0, 0.0, 0.0), "upper": Vector3(20.0, 0.0, 0.0), "body": Vector4(4.0, 0.0, -0.05, 0.18)},
		},
		"cast": {
			"wind_up": {"arms": Vector3(-45.0, 0.0, 104.0), "forearms": Vector3(-5.0, 0.0, 0.0), "upper": Vector3(-10.0, 0.0, 0.0), "body": Vector4(0.0, 0.0, 0.32, 0.0)},
			"strike": {"front_legs": Vector3(-13.0, 0.0, 0.0), "arms": Vector3(-60.0, 0.0, 0.0), "forearms": Vector3(40.0, 0.0, 0.0), "upper": Vector3(11.0, 0.0, 0.0), "body": Vector4(0.0, 0.0, -0.14, 0.04)},
		},
	}
