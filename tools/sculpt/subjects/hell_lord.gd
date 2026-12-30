extends "res://tools/sculpt/parts/demon.gd"

const IRON := Color(0.20, 0.19, 0.21)
const GOLD := Color(0.62, 0.42, 0.15)
const BONE := Color(0.70, 0.61, 0.46)
const WING := Color(0.33, 0.055, 0.050)
const ROBE := Color(0.20, 0.030, 0.035)
const LEATHER := Color(0.15, 0.10, 0.08)
const FIRE := Color(1.0, 0.44, 0.08)
const HEAT := Color(1.0, 0.80, 0.34)
const WING_FLAP := 0.16
const WING_ROOT := Vector3(0.170, 1.330, -0.200)
const WRIST := Vector3(0.700, 1.930, -0.330)
const TIPS: Array[Vector3] = [Vector3(1.330, 2.130, -0.470), Vector3(1.520, 1.560, -0.590), Vector3(1.300, 1.020, -0.620), Vector3(0.860, 0.740, -0.560), Vector3(0.260, 0.800, -0.330)]
const HOLES: Array[Array] = [
	[1, Vector3(1.080, 1.780, -0.440), Vector3(1.240, 1.760, -0.490), 0.040],
	[1, Vector3(1.020, 1.360, -0.480), Vector3(1.100, 1.220, -0.540), 0.034],
	[-1, Vector3(1.140, 1.560, -0.480), Vector3(1.260, 1.400, -0.540), 0.046],
	[-1, Vector3(0.760, 1.260, -0.430), Vector3(0.800, 1.080, -0.480), 0.036],
]
const SKIN_THICKNESS := 0.022
const CROWN_SPIKES := 7
const SWORD_BENDS := 7
const CHAIN_LINKS := 8


func _init() -> void:
	skin = Color(0.215, 0.185, 0.190)
	limbs = Color(0.145, 0.125, 0.130)
	claws = Color(0.60, 0.52, 0.38)
	fangs = Color(0.84, 0.76, 0.56)
	horn = Color(0.64, 0.55, 0.40)
	glow = Color(1.0, 0.78, 0.26)
	relief = 0.7
	stoop = 9.0
	size = 2.06
	bulk = 1.22
	wing_span = 1.0
	triangles = 4600
	leg_swing = 0.42
	arm_swing = 0.32


func build(s: Sculpture) -> void:
	super(s)
	s.texture_size = 512


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 1.1, "rim_color": Color(1.0, 0.62, 0.36), "eye_glow": 2.0}


func add_clothes(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.30)
	s.paint(Surface.CLOTH, ROBE, 1.5)
	s.skirt(Vector3(0.0, 0.20, -0.02), Vector3(0.0, 0.84, -0.01), 0.330, 0.200, 0.85, Vector2(9.0, 0.075))
	s.carve(func() -> void:
		for side in SIDES:
			s.block(Vector3(0.150 * side, 0.250, 0.300), Vector3(0.170, 0.900, 0.420), Vector3(0.0, 0.0, 10.0 * side), 0.35, 0.02)
	)
	s.paint(Surface.METAL, IRON)
	for side in SIDES:
		s.block(Vector3(0.225 * side, 0.690, 0.030), Vector3(0.060, 0.260, 0.240), Vector3(0.0, 0.0, 17.0 * side), 0.85, 0.02)
		s.block(Vector3(0.262 * side, 0.565, 0.030), Vector3(0.050, 0.190, 0.210), Vector3(0.0, 0.0, 20.0 * side), 0.60, 0.02)
	s.stop_moving()
	s.paint(Surface.METAL, GOLD)
	s.hoop(Vector3(0.0, 0.850, -0.010), Vector2(0.212, 0.182), 0.034)
	s.paint(Surface.BONE, BONE)
	_add_little_skull(s, Vector3(0.0, 0.840, 0.200), 0.080)


func add_chest(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	s.melt(0.020)
	for side in SIDES:
		s.egg(Vector3(0.115 * side, 1.200, 0.150), Vector3(0.150, 0.125, 0.085), Vector3(14.0, 20.0 * side, 8.0 * side))
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.path([Vector3(0.010, 1.320, 0.230), Vector3(-0.020, 1.190, 0.255), Vector3(0.015, 1.080, 0.225), Vector3(0.0, 0.930, 0.170)], [0.016, 0.036, 0.030, 0.012])
	)
	s.paint(Surface.FLAME, FIRE)
	s.path([Vector3(0.010, 1.310, 0.195), Vector3(-0.020, 1.190, 0.212), Vector3(0.015, 1.080, 0.190), Vector3(0.0, 0.940, 0.145)], [0.014, 0.034, 0.028, 0.010])
	s.paint(Surface.METAL, GOLD)
	for side in SIDES:
		s.path([Vector3(0.045 * side, 1.330, 0.190), Vector3(0.065 * side, 1.190, 0.246), Vector3(0.050 * side, 1.070, 0.210)], [0.013, 0.016, 0.012])
	for side in SIDES:
		_add_pauldron(s, side)
	s.paint(Surface.BONE, BONE)
	for spine in 5:
		var root := Vector3(0.0, 1.400 - 0.115 * spine, -0.215 + 0.018 * spine)
		s.limb(root, root + Vector3(0.0, 0.110, -0.170 + 0.014 * spine), 0.040, 0.004)


func _add_pauldron(s: Sculpture, side: float) -> void:
	var middle := Vector3(0.345 * side, 1.330, -0.010)
	s.paint(Surface.METAL, IRON)
	s.melt(0.012)
	s.egg(middle, Vector3(0.190, 0.115, 0.185), Vector3(0.0, 0.0, -20.0 * side))
	s.egg(middle + Vector3(0.065 * side, -0.090, 0.0), Vector3(0.150, 0.095, 0.165), Vector3(0.0, 0.0, -34.0 * side))
	s.melt(0.0)
	s.paint(Surface.METAL, GOLD)
	s.hoop(middle + Vector3(0.012 * side, -0.030, 0.0), Vector2(0.196, 0.192), 0.020, Vector3(0.0, 0.0, -20.0 * side))
	s.paint(Surface.BONE, BONE)
	for spike in 3:
		var along := float(spike - 1)
		var root := middle + Vector3(0.060 * side, 0.085, 0.105 * along)
		var tall := 0.300 if spike == 1 else 0.210
		s.path([root, root + Vector3(0.100 * side, tall * 0.5, 0.030 * along), root + Vector3(0.110 * side, tall, 0.050 * along)], [0.042, 0.032, 0.004])


func _add_horns(s: Sculpture) -> void:
	s.paint(Surface.BONE, horn)
	s.melt(0.010)
	for side in SIDES:
		s.path(
			[Vector3(0.080 * side, 1.520, 0.150), Vector3(0.230 * side, 1.580, 0.080), Vector3(0.390 * side, 1.690, 0.030), Vector3(0.470 * side, 1.870, 0.060), Vector3(0.420 * side, 2.050, 0.140), Vector3(0.310 * side, 2.160, 0.210)],
			[0.066, 0.064, 0.054, 0.042, 0.026, 0.004]
		)
		s.path([Vector3(0.095 * side, 1.440, 0.150), Vector3(0.200 * side, 1.400, 0.180), Vector3(0.240 * side, 1.330, 0.280)], [0.036, 0.030, 0.004])
	s.melt(0.0)
	s.paint(Surface.METAL, GOLD)
	for side in SIDES:
		s.hoop(Vector3(0.285 * side, 1.617, 0.062), Vector2(0.066, 0.066), 0.022, Vector3(0.0, 0.0, 58.0 * side))
	s.hoop(Vector3(0.0, 1.535, 0.170), Vector2(0.116, 0.130), 0.026, Vector3(-8.0, 0.0, 0.0))
	for spike in CROWN_SPIKES:
		var angle := PI * (0.06 + 0.88 * spike / float(CROWN_SPIKES - 1))
		var out := Vector3(cos(angle) * 0.112, 0.0, sin(angle) * 0.126)
		s.limb(Vector3(0.0, 1.545, 0.170) + out, Vector3(0.0, 1.650 + 0.055 * (spike % 2), 0.165) + out * 1.25, 0.022, 0.003)
	for flame in 9:
		var across := 0.026 * (flame - 4)
		var tall := 0.30 - 0.030 * absf(flame - 4) + 0.10 * (flame % 2)
		var deep := -0.045 * (flame % 3)
		s.paint(Surface.FLAME, HEAT if flame % 3 == 1 else FIRE)
		s.path([Vector3(across, 1.560, 0.140 + deep), Vector3(across * 1.7, 1.560 + tall * 0.5, 0.080 + deep), Vector3(across * 1.2, 1.560 + tall, -0.030 + deep)], [0.038, 0.028, 0.004])


func _add_arm(s: Sculpture, side: float) -> void:
	super(s, side)
	s.swing_from(SHOULDER_HEIGHT, -arm_swing * side, _get_shoulder_depth())
	s.strike_with_forearm(side)
	var elbow := Vector3((0.215 + 0.15 * bulk) * side, 0.96, -0.02)
	var wrist := Vector3((0.205 + 0.15 * bulk) * side, 0.72, 0.17)
	s.paint(Surface.METAL, IRON)
	s.limb(elbow.lerp(wrist, 0.18), elbow.lerp(wrist, 0.86), 0.082, 0.066)
	s.paint(Surface.METAL, GOLD)
	s.limb(elbow.lerp(wrist, 0.80), elbow.lerp(wrist, 0.92), 0.075, 0.074)
	s.paint(Surface.BONE, BONE)
	s.limb(elbow + Vector3(0.0, 0.0, -0.030), elbow + Vector3(0.050 * side, 0.090, -0.190), 0.042, 0.004)
	if side > 0.0:
		_add_sword(s, wrist + Vector3(0.0, -0.070, 0.060))
	else:
		_add_chain(s, wrist + Vector3(0.0, -0.080, 0.060))
	s.stop_moving()


func _add_sword(s: Sculpture, hand: Vector3) -> void:
	var way := Vector3(0.36, 0.86, 0.36).normalized()
	var across := Vector3(0.92, -0.38, 0.0).normalized()
	var face := across.cross(way)
	s.paint(Surface.LEATHER, LEATHER)
	s.limb(hand - way * 0.20, hand + way * 0.12, 0.026, 0.026)
	s.paint(Surface.METAL, GOLD)
	s.egg(hand - way * 0.22, Vector3.ONE * 0.044)
	s.path([hand + way * 0.24 - across * 0.24, hand + way * 0.13, hand + way * 0.24 + across * 0.24], [0.008, 0.046, 0.008])
	var line: Array[Vector3] = []
	var wide: Array[float] = []
	for bend in SWORD_BENDS:
		line.append(hand + way * (0.14 + 0.200 * bend) + across * 0.030 * sin(bend * PI * 0.5))
		wide.append(0.098 - 0.006 * bend if bend < SWORD_BENDS - 1 else 0.004)
	s.paint(Surface.METAL, IRON.lightened(0.10))
	s.melt(0.006)
	s.path(line, wide, 0.30, face)
	s.melt(0.0)
	s.paint(Surface.GLOW, HEAT)
	for bend in SWORD_BENDS - 2:
		s.limb(line[bend], line[bend + 1], 0.030, 0.027, 1.25, face)
	s.paint(Surface.FLAME, FIRE)
	for tongue in 5:
		var edge := 1.0 if tongue % 2 == 0 else -1.0
		var root := hand + way * (0.36 + 0.200 * tongue) + across * 0.075 * edge
		s.path([root, root + way * 0.100 + across * 0.060 * edge, root + way * 0.240 + across * 0.050 * edge], [0.040, 0.030, 0.003], 0.6, face)


func _add_chain(s: Sculpture, hand: Vector3) -> void:
	s.paint(Surface.METAL, IRON.lightened(0.12))
	for link in CHAIN_LINKS:
		var share := link / float(CHAIN_LINKS - 1)
		var spot := hand + Vector3(-0.050 * sin(share * PI), -0.390 * share, 0.060 * share)
		s.hoop(spot, Vector2(0.034, 0.034), 0.012, Vector3(90.0, 90.0 * (link % 2), 0.0))
	s.paint(Surface.BONE, BONE)
	_add_little_skull(s, hand + Vector3(0.0, -0.450, 0.080), 0.085)


func _add_little_skull(s: Sculpture, spot: Vector3, wide: float) -> void:
	s.melt(0.012)
	s.egg(spot, Vector3(0.90, 0.95, 0.95) * wide)
	s.egg(spot + Vector3(0.0, -0.75, 0.35) * wide, Vector3(0.62, 0.48, 0.55) * wide)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(spot + Vector3(0.36 * side, -0.08, 0.80) * wide, Vector3(0.24, 0.20, 0.20) * wide)


func _add_wing(s: Sculpture, side: float) -> void:
	s.flap_from(FLIGHT_HEIGHT, WING_FLAP)
	s.strike_with_wing(side)
	s.paint(Surface.MEMBRANE, WING, 0.3)
	s.melt(0.012)
	for index in TIPS.size() - 1:
		_add_panel(s, _mirror(WRIST, side), _mirror(TIPS[index], side), _mirror(TIPS[index + 1], side))
	_add_panel(s, _mirror(WRIST, side), _mirror(TIPS[4], side), _mirror(WING_ROOT, side))
	s.melt(0.0)
	s.paint(Surface.MEMBRANE, WING.darkened(0.35), 0.3)
	s.carve(func() -> void:
		for index in TIPS.size() - 1:
			_carve_bay(s, _mirror(WRIST, side), _mirror(TIPS[index], side), _mirror(TIPS[index + 1], side))
		for hole in HOLES:
			if signf(hole[0]) == side:
				s.limb(_mirror(hole[1], side), _mirror(hole[2], side), hole[3], float(hole[3]) * 0.4)
	)
	_add_wing_bones(s, side)


func _mirror(place: Vector3, side: float) -> Vector3:
	return Vector3(place.x * side, place.y, place.z)


func _add_panel(s: Sculpture, root: Vector3, first: Vector3, second: Vector3) -> void:
	var middle := (first + second) * 0.5
	var half := first.distance_to(second) * 0.5
	var facing := (first - root).cross(second - root)
	s.limb(root, middle.lerp(root, 0.08), half * 0.20, half, SKIN_THICKNESS / half, facing)
	s.limb(root.lerp(middle, 0.12), root.lerp(middle, 0.55), half * 0.25, half * 0.62, SKIN_THICKNESS / (half * 0.62), facing)


func _carve_bay(s: Sculpture, root: Vector3, first: Vector3, second: Vector3) -> void:
	var middle := (first + second) * 0.5
	var half := first.distance_to(second) * 0.5
	var out := (middle - root).normalized()
	s.egg(middle + out * half * 0.55, Vector3.ONE * half * 0.80)


func _add_wing_bones(s: Sculpture, side: float) -> void:
	var wrist := _mirror(WRIST, side)
	s.paint(surface, limbs, relief)
	s.melt(0.016)
	s.path([_mirror(WING_ROOT, side), _mirror(Vector3(0.430, 1.500, -0.330), side), wrist], [0.072, 0.054, 0.044])
	s.melt(0.0)
	s.paint(Surface.BONE, BONE.darkened(0.22))
	for tip in TIPS:
		var end := _mirror(tip, side)
		var joint := wrist.lerp(end, 0.45) + Vector3(0.0, 0.035, -0.020)
		s.path([wrist, joint, end], [0.030, 0.023, 0.006])
	s.paint(Surface.BONE, BONE)
	s.path([wrist, wrist + Vector3(0.020 * side, 0.150, 0.050), wrist + Vector3(0.050 * side, 0.240, 0.150)], [0.044, 0.032, 0.004])


func get_strikes() -> Dictionary:
	return {
		"size": size,
		"bends_between": Vector2(0.80, 1.06),
		"joints": {"arms": Vector3(0.311, 1.235, 0.078), "forearms": Vector3(0.398, 0.955, 0.058), "wings": Vector3(0.17, 1.32, -0.11)},
		"blow": {
			"wind_up": {"left_arm": Vector3(-112.0, 0.0, 14.0), "left_forearm": Vector3(4.0, 0.0, 0.0), "right_arm": Vector3(-30.0, 0.0, 48.0), "wings": Vector3(0.0, 0.0, 22.0), "body": Vector4(-14.0, 12.0, 0.03, -0.06)},
			"strike": {"left_arm": Vector3(-52.0, 0.0, -10.0), "left_forearm": Vector3(74.0, 0.0, 0.0), "right_arm": Vector3(30.0, 0.0, 20.0), "wings": Vector3(0.0, 0.0, -24.0), "body": Vector4(30.0, -14.0, -0.08, 0.12)},
		},
		"charge": {
			"wind_up": {"arms": Vector3(36.0, 0.0, 24.0), "wings": Vector3(0.0, 26.0, 14.0), "body": Vector4(-18.0, 0.0, -0.05, -0.14)},
			"strike": {"left_arm": Vector3(-46.0, 0.0, 0.0), "left_forearm": Vector3(46.0, 0.0, 0.0), "right_arm": Vector3(40.0, 0.0, 16.0), "wings": Vector3(0.0, 44.0, -10.0), "body": Vector4(30.0, 0.0, -0.08, 0.18)},
		},
		"cast": {
			"wind_up": {"left_arm": Vector3(-84.0, 0.0, 34.0), "right_arm": Vector3(-20.0, 0.0, 96.0), "wings": Vector3(0.0, 0.0, 28.0), "body": Vector4(-13.0, 0.0, 0.04, -0.02)},
			"strike": {"arms": Vector3(-62.0, 0.0, 6.0), "wings": Vector3(0.0, -20.0, -20.0), "body": Vector4(16.0, 0.0, -0.04, 0.08)},
		},
	}
