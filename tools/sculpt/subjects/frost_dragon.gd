extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Mineral := preload("res://tools/sculpt/parts/mineral.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SCALE := Color(0.185, 0.205, 0.245)
const DARK_SCALE := Color(0.110, 0.120, 0.150)
const PLATE := Color(0.44, 0.40, 0.34)
const SKIN := Color(0.270, 0.155, 0.135)
const FINGER := Color(0.15, 0.15, 0.17)
const HORN := Color(0.42, 0.36, 0.28)
const CLAW := Color(0.16, 0.14, 0.14)
const TOOTH := Color(0.80, 0.73, 0.56)
const SCAR := Color(0.50, 0.30, 0.28)
const HOLLOW := Color(0.05, 0.02, 0.025)
const ICE := Color(0.10, 0.27, 0.37)
const ROCK := Color(0.20, 0.21, 0.24)
const WOOD := Color(0.36, 0.26, 0.17)
const STEEL := Color(0.45, 0.46, 0.49)
const FLAG := Color(0.34, 0.07, 0.06)
const EYE := Color(0.62, 0.95, 1.0)
const SIZE := 1.7
const HEAD_SIZE := 1.18
const HIP_HEIGHT := 0.80
const LEG_SWING := 0.42
const WING_HEIGHT := 1.22
const WING_FLAP := 0.24
const SKIN_THICKNESS := 0.026
const JAW: Array[Sculpture.Part] = [Sculpture.Part.JAW, Sculpture.Part.UPPER]
const NECK: Array[Vector3] = [Vector3(0.0, 1.985, 1.060), Vector3(0.0, 1.800, 0.880), Vector3(0.0, 1.450, 0.740), Vector3(0.0, 1.110, 0.500)]
const NECK_RADII: Array[float] = [0.125, 0.140, 0.180, 0.270]
const BACK: Array[Vector3] = [Vector3(0.0, 1.080, 0.460), Vector3(0.0, 1.020, -0.100), Vector3(0.0, 0.930, -0.620)]
const BACK_RADII: Array[float] = [0.330, 0.310, 0.240]
const TAIL: Array[Vector3] = [Vector3(0.0, 0.930, -0.600), Vector3(0.060, 0.790, -1.000), Vector3(0.170, 0.610, -1.380), Vector3(0.130, 0.450, -1.760), Vector3(-0.080, 0.350, -2.100), Vector3(-0.330, 0.330, -2.380)]
const TAIL_RADII: Array[float] = [0.240, 0.185, 0.135, 0.098, 0.068, 0.030]
const WRIST := Vector3(0.980, 1.960, -0.060)
const ELBOW := Vector3(0.560, 1.560, -0.080)
const WING_ROOT := Vector3(0.220, 1.200, 0.240)
const TIPS: Array[Vector3] = [Vector3(1.700, 2.420, -0.260), Vector3(1.900, 1.780, -0.480), Vector3(1.600, 1.200, -0.680), Vector3(1.040, 0.900, -0.800), Vector3(0.250, 1.000, -0.640)]
const HOLES: Array[Array] = [
	[1, Vector3(1.360, 2.040, -0.205), Vector3(1.560, 2.060, -0.300), 0.050],
	[1, Vector3(1.330, 1.660, -0.290), Vector3(1.480, 1.540, -0.420), 0.044],
	[1, Vector3(0.800, 1.330, -0.370), Vector3(0.880, 1.180, -0.520), 0.040],
	[-1, Vector3(1.420, 2.140, -0.200), Vector3(1.540, 2.180, -0.250), 0.036],
	[-1, Vector3(1.320, 1.700, -0.270), Vector3(1.560, 1.480, -0.460), 0.064],
	[-1, Vector3(1.130, 1.480, -0.370), Vector3(1.180, 1.260, -0.520), 0.046],
]


func build(s: Sculpture) -> void:
	s.cell = 0.027
	s.triangles = 3300
	s.texture_size = 512
	s.scale_everything(SIZE)
	s.bob_with_steps()
	s.flap_from(WING_HEIGHT, WING_FLAP)
	for side in SIDES:
		s.strike_with_wing(side)
		_add_wing_skin(s, side)
	for side in SIDES:
		s.strike_with_wing(side)
		_add_wing_bones(s, side)
	s.stop_moving()
	_add_body(s)
	_add_spine(s)
	_add_head(s)
	_add_wounds(s)
	for side in SIDES:
		_add_front_leg(s, side)
		_add_back_leg(s, side)


func get_look() -> Dictionary:
	return {"brightness": 1.65, "rim_strength": 1.0, "rim_color": Color(0.62, 0.74, 0.86), "eye_glow": 1.8}


func _mirror(place: Vector3, side: float) -> Vector3:
	return Vector3(place.x * side, place.y, place.z)


func _add_wing_skin(s: Sculpture, side: float) -> void:
	s.paint(Surface.MEMBRANE, SKIN)
	s.melt(0.012)
	for index in TIPS.size() - 1:
		var from := WRIST if index < 3 else ELBOW
		_add_panel(s, _mirror(from, side), _mirror(TIPS[index], side), _mirror(TIPS[index + 1], side))
	_add_panel(s, _mirror(WRIST, side), _mirror(TIPS[3], side), _mirror(ELBOW, side))
	_add_panel(s, _mirror(ELBOW, side), _mirror(TIPS[4], side), _mirror(WING_ROOT, side))
	s.melt(0.0)
	s.paint(Surface.MEMBRANE, SKIN.darkened(0.35))
	s.carve(func() -> void:
		for index in TIPS.size() - 1:
			_carve_bay(s, _mirror(WRIST if index < 3 else ELBOW, side), _mirror(TIPS[index], side), _mirror(TIPS[index + 1], side))
		for hole in HOLES:
			if signf(hole[0]) == side:
				s.limb(_mirror(hole[1], side), _mirror(hole[2], side), hole[3], float(hole[3]) * 0.45)
	)


func _add_panel(s: Sculpture, root: Vector3, first: Vector3, second: Vector3) -> void:
	var middle := (first + second) * 0.5
	var half := first.distance_to(second) * 0.5
	var facing := (first - root).cross(second - root)
	var end := middle.lerp(root, 0.10)
	s.limb(root, end, half * 0.20, half, SKIN_THICKNESS / half, facing)
	s.limb(root.lerp(middle, 0.12), root.lerp(middle, 0.55), half * 0.25, half * 0.62, SKIN_THICKNESS / (half * 0.62), facing)


func _carve_bay(s: Sculpture, root: Vector3, first: Vector3, second: Vector3) -> void:
	var middle := (first + second) * 0.5
	var half := first.distance_to(second) * 0.5
	var out := (middle - root).normalized()
	s.egg(middle + out * half * 0.52, Vector3.ONE * half * 0.80)


func _add_wing_bones(s: Sculpture, side: float) -> void:
	s.paint(Surface.SCALES, FINGER)
	s.melt(0.02)
	s.path([_mirror(WING_ROOT, side), _mirror(ELBOW, side), _mirror(WRIST, side)], [0.110, 0.066, 0.052])
	s.paint(Surface.LEATHER, FINGER)
	for index in 4:
		var tip := _mirror(TIPS[index], side)
		var joint := _mirror(WRIST, side).lerp(tip, 0.45) + Vector3.UP * 0.045
		s.path([_mirror(WRIST, side), joint, tip], [0.036, 0.028, 0.008])
	s.melt(0.0)
	s.paint(Surface.BONE, HORN)
	var wrist := _mirror(WRIST, side)
	s.path([wrist, wrist + Vector3(0.03 * side, 0.10, 0.10), wrist + Vector3(0.05 * side, 0.10, 0.24)], [0.040, 0.030, 0.004])
	for index in 4:
		var tip := _mirror(TIPS[index], side)
		var way := (tip - wrist).normalized()
		s.limb(tip - way * 0.03, tip + way * 0.10, 0.017, 0.003)


func _add_body(s: Sculpture) -> void:
	s.paint(Surface.SCALES, SCALE)
	s.melt(0.05)
	s.strike_with([Sculpture.Part.UPPER])
	s.path(NECK, NECK_RADII)
	s.strike_with([])
	s.path(BACK, BACK_RADII)
	s.path(TAIL, TAIL_RADII)
	for side in SIDES:
		s.limb(Vector3(0.190 * side, 1.210, 0.260), Vector3(0.330 * side, 0.880, 0.380), 0.170, 0.150)
	s.melt(0.012)
	s.paint(Surface.LEATHER, PLATE)
	s.strike_with([Sculpture.Part.UPPER])
	for plate in 6:
		var share := plate / 5.0
		var place := NECK[1].lerp(NECK[3], share)
		var wide := lerpf(0.095, 0.200, share)
		s.egg(place + Vector3(0.0, -0.050 - 0.080 * share, 0.080 + 0.110 * share), Vector3(wide, 0.052, wide * 0.60), Vector3(-38.0, 0.0, 0.0))
	s.strike_with([])
	for plate in 6:
		s.egg(Vector3(0.0, 0.765 + 0.012 * plate, 0.480 - 0.200 * plate), Vector3(0.215 - 0.012 * plate, 0.080, 0.125), Vector3(12.0, 0.0, 0.0))
	s.melt(0.0)


func _add_spine(s: Sculpture) -> void:
	var line: Array[Vector3] = []
	line.append_array(NECK)
	line.append_array(BACK.slice(1))
	line.append_array(TAIL.slice(1))
	var radii: Array[float] = []
	radii.append_array(NECK_RADII)
	radii.append_array(BACK_RADII.slice(1))
	radii.append_array(TAIL_RADII.slice(1))
	for index in line.size() - 1:
		var parts: Array[Sculpture.Part] = []
		if index < NECK.size() - 1:
			parts.append(Sculpture.Part.UPPER)
		s.strike_with(parts)
		for step in 2:
			var share := step * 0.5
			var place := line[index].lerp(line[index + 1], share)
			var along := (line[index + 1] - line[index]).normalized()
			var up := (Vector3.UP - along * along.y).normalized()
			var number := index * 2 + step
			var tall := (0.40 if number > 3 and number < 12 else 0.25) * (0.82 + 0.30 * (number % 3)) * (1.0 if number < 14 else 0.6)
			var root := place + up * lerpf(radii[index], radii[index + 1], share) * 0.86
			s.paint(Surface.BONE, HORN.darkened(0.14 * (number % 3)))
			s.blade(root - up * 0.05, root + up * tall + along * tall * 0.75, 0.060 + tall * 0.24, 0.044, Vector3.RIGHT, 0.0 if number == 6 else 0.9)
	for shard: Array in [
		[Vector3(0.150, 1.300, 0.060), Vector3(0.200, 0.330, -0.160), 0.110, false],
		[Vector3(-0.170, 1.270, -0.120), Vector3(-0.240, 0.250, -0.170), 0.100, true],
		[Vector3(0.140, 1.170, -0.420), Vector3(0.170, 0.210, -0.200), 0.090, false],
	]:
		Mineral.add_growth(s, shard[0], shard[1], shard[2], ICE, ROCK, 1, shard[3])
	var end := TAIL[5]
	s.paint(Surface.BONE, HORN)
	for spike: Vector3 in [Vector3(-0.26, 0.03, -0.22), Vector3(-0.16, 0.12, 0.10), Vector3(0.05, 0.10, -0.23), Vector3(-0.25, 0.17, -0.05)]:
		s.limb(end - spike * 0.15, end + spike, 0.036, 0.004)


func _add_head(s: Sculpture) -> void:
	var grown := Basis.from_scale(Vector3.ONE * HEAD_SIZE)
	s.place(Transform3D(grown, NECK[0] - grown * NECK[0]))
	s.strike_with([Sculpture.Part.UPPER])
	s.refine(1.7)
	s.paint(Surface.SCALES, SCALE.lightened(0.04))
	s.melt(0.025)
	s.limb(Vector3(0.0, 1.990, 1.240), Vector3(0.0, 2.040, 1.060), 0.120, 0.130)
	s.limb(Vector3(0.0, 1.880, 1.600), Vector3(0.0, 1.990, 1.260), 0.062, 0.105)
	for side in SIDES:
		s.limb(Vector3(0.035 * side, 1.920, 1.605), Vector3(0.095 * side, 2.040, 1.280), 0.032, 0.046)
		s.egg(Vector3(0.095 * side, 1.900, 1.150), Vector3(0.060, 0.080, 0.110))
	s.paint(Surface.LEATHER, PLATE.darkened(0.25))
	s.strike_with(JAW)
	s.limb(Vector3(0.0, 1.690, 1.500), Vector3(0.0, 1.850, 1.130), 0.042, 0.085)
	s.strike_with([Sculpture.Part.UPPER])
	s.melt(0.006)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.102 * side, 1.985, 1.330), Vector3(0.034, 0.022, 0.040), Vector3(16.0, 0.0, 18.0 * side))
			s.egg(Vector3(0.032 * side, 1.925, 1.655), Vector3(0.012, 0.012, 0.026))
	)
	s.melt(0.0)
	s.paint(Surface.SKIN, SCAR.darkened(0.3), 0.4)
	s.strike_with(JAW)
	s.limb(Vector3(0.0, 1.735, 1.440), Vector3(0.0, 1.850, 1.180), 0.022, 0.050, 0.6)
	s.strike_with([Sculpture.Part.UPPER])
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.098 * side, 1.986, 1.318), Vector3(0.020, 0.013, 0.020))
	s.paint(Surface.BONE, TOOTH)
	for side in SIDES:
		for tooth in 6:
			var share := tooth / 5.0
			var upper := Vector3(lerpf(0.032, 0.092, share) * side, lerpf(1.840, 1.900, share), lerpf(1.635, 1.260, share))
			s.limb(upper, upper + Vector3(0.006 * side, -0.080 + 0.045 * share + 0.02 * (tooth % 2), 0.010), 0.013, 0.002)
			var lower := Vector3(lerpf(0.026, 0.074, share) * side, lerpf(1.715, 1.850, share), lerpf(1.505, 1.220, share))
			s.strike_with(JAW)
			s.limb(lower, lower + Vector3(0.004 * side, 0.062 - 0.035 * share, 0.008), 0.011, 0.002)
			s.strike_with([Sculpture.Part.UPPER])
	_add_horns(s)
	s.paint(Surface.MINERAL, ICE.lightened(0.08))
	s.strike_with(JAW)
	for icicle in 4:
		var root := Vector3(0.022 * (icicle % 2 * 2 - 1), 1.680 + 0.052 * icicle, 1.450 - 0.090 * icicle)
		s.spar(root, root + Vector3(0.0, -0.110 - 0.035 * (icicle % 3), 0.0), 0.036, 0.030, 0.8)
	s.refine(1.0)
	s.strike_with([])
	s.reset_place()


func _add_horns(s: Sculpture) -> void:
	s.melt(0.006)
	for side in SIDES:
		s.paint(Surface.BONE, HORN)
		var root := Vector3(0.085 * side, 2.110, 1.120)
		s.path([root, root + Vector3(0.095 * side, 0.140, -0.160), root + Vector3(0.165 * side, 0.240, -0.390)], [0.060, 0.052, 0.040])
		if side > 0.0:
			var bend := root + Vector3(0.165, 0.240, -0.390)
			s.path([bend, bend + Vector3(0.015, 0.110, -0.200), bend + Vector3(-0.045, 0.260, -0.300)], [0.040, 0.026, 0.004])
		s.paint(Surface.BONE, HORN.darkened(0.25))
		var low := Vector3(0.130 * side, 1.990, 1.100)
		s.path([low, low + Vector3(0.110 * side, 0.020, -0.120), low + Vector3(0.150 * side, 0.070, -0.290)], [0.040, 0.030, 0.004])
		s.path([low + Vector3(0.0, -0.110, 0.010), low + Vector3(0.085 * side, -0.140, -0.080), low + Vector3(0.110 * side, -0.130, -0.200)], [0.032, 0.022, 0.003])
		for ridge in 3:
			var place := Vector3((0.078 + 0.010 * ridge) * side, 2.030 + 0.026 * ridge, 1.375 - 0.080 * ridge)
			s.limb(place, place + Vector3(0.022 * side, 0.060 + 0.012 * ridge, -0.045), 0.022, 0.003)
		s.limb(Vector3(0.022 * side, 1.950, 1.590), Vector3(0.030 * side, 2.020, 1.555), 0.020, 0.003)
	s.melt(0.0)


func _add_wounds(s: Sculpture) -> void:
	s.paint(Surface.SKIN, SCAR, 0.4)
	for cut in 3:
		var from := Vector3(-0.235 - 0.030 * cut, 1.230 - 0.020 * cut, 0.180 - 0.110 * cut)
		s.path([from, from + Vector3(-0.060, -0.120, -0.050), from + Vector3(-0.055, -0.260, -0.060)], [0.010, 0.024, 0.006])
	s.strike_with([Sculpture.Part.UPPER])
	s.path([Vector3(0.150, 1.650, 0.850), Vector3(0.175, 1.520, 0.790), Vector3(0.190, 1.400, 0.780)], [0.008, 0.022, 0.006])
	s.limb(Vector3(-0.030, 2.030, 1.420), Vector3(-0.115, 1.940, 1.250), 0.014, 0.008)
	s.strike_with([])
	s.paint(Surface.BARK, WOOD, 0.7)
	s.limb(Vector3(-0.140, 1.180, -0.360), Vector3(-0.400, 1.860, -0.560), 0.021, 0.019)
	s.limb(Vector3(0.200, 1.180, 0.200), Vector3(0.460, 1.560, 0.260), 0.018, 0.016)
	s.paint(Surface.METAL, STEEL)
	s.limb(Vector3(-0.110, 1.100, -0.340), Vector3(-0.190, 1.310, -0.400), 0.036, 0.028)
	s.paint(Surface.CLOTH, FLAG, 1.9)
	s.path([Vector3(-0.385, 1.800, -0.550), Vector3(-0.420, 1.660, -0.680), Vector3(-0.390, 1.480, -0.720)], [0.070, 0.095, 0.020], 0.22, Vector3.RIGHT)


func _add_toes(s: Sculpture, foot: Vector3, side: float, length: float) -> void:
	for toe in 3:
		var spread := 0.075 * (toe - 1)
		var knuckle := foot + Vector3(spread * 1.3, -0.005, length)
		s.paint(Surface.SCALES, DARK_SCALE)
		s.limb(foot + Vector3(spread * 0.5, 0.0, 0.03), knuckle, 0.052, 0.036)
		s.paint(Surface.BONE, CLAW)
		s.path([knuckle, knuckle + Vector3(spread * 0.25, 0.010, 0.060), knuckle + Vector3(spread * 0.35, -0.040, 0.130)], [0.032, 0.024, 0.003])
	s.paint(Surface.BONE, CLAW)
	s.limb(foot + Vector3(-0.05 * side, 0.02, -0.05), foot + Vector3(-0.07 * side, -0.03, -0.15), 0.026, 0.003)


func _add_front_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side, 0.38)
	s.paint(Surface.SCALES, SCALE.darkened(0.12))
	s.melt(0.03)
	s.limb(Vector3(0.310 * side, 0.940, 0.390), Vector3(0.440 * side, 0.540, 0.270), 0.155, 0.095)
	s.paint(Surface.SCALES, DARK_SCALE)
	s.limb(Vector3(0.440 * side, 0.540, 0.270), Vector3(0.440 * side, 0.120, 0.450), 0.092, 0.062)
	s.melt(0.012)
	_add_toes(s, Vector3(0.440 * side, 0.065, 0.480), side, 0.130)
	s.melt(0.0)
	s.paint(Surface.BONE, HORN.darkened(0.2))
	s.limb(Vector3(0.460 * side, 0.560, 0.220), Vector3(0.510 * side, 0.640, 0.060), 0.036, 0.004)
	s.stop_moving()


func _add_back_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, -LEG_SWING * side, -0.48)
	s.paint(Surface.SCALES, SCALE.darkened(0.12))
	s.melt(0.03)
	s.limb(Vector3(0.250 * side, 0.940, -0.520), Vector3(0.440 * side, 0.560, -0.340), 0.215, 0.115)
	s.paint(Surface.SCALES, DARK_SCALE)
	s.limb(Vector3(0.440 * side, 0.560, -0.340), Vector3(0.440 * side, 0.270, -0.680), 0.100, 0.062)
	s.limb(Vector3(0.440 * side, 0.270, -0.680), Vector3(0.450 * side, 0.090, -0.530), 0.062, 0.062)
	s.melt(0.012)
	_add_toes(s, Vector3(0.450 * side, 0.065, -0.500), side, 0.140)
	s.melt(0.0)
	s.stop_moving()


func get_strikes() -> Dictionary:
	return {
		"size": SIZE,
		"bends_between": Vector2(0.80, 4.0),
		"upper_ramp": 0.90,
		"joints": {"wings": Vector3(0.22, 1.16, 0.0), "upper": NECK[3], "jaw": Vector3(0.0, 1.85, 1.13)},
		"blow": {
			"wind_up": {"wings": Vector3(0.0, 0.0, 30.0), "upper": Vector3(-26.0, 0.0, 0.0), "jaw": Vector3(4.0, 0.0, 0.0), "body": Vector4(0.0, 0.0, 0.10, -0.10)},
			"strike": {"wings": Vector3(0.0, -10.0, -44.0), "upper": Vector3(34.0, 0.0, 0.0), "jaw": Vector3(24.0, 0.0, 0.0), "body": Vector4(0.0, 0.0, -0.12, 0.10)},
		},
		"charge": {
			"wind_up": {"wings": Vector3(0.0, 34.0, 8.0), "upper": Vector3(-30.0, 0.0, 0.0), "body": Vector4(0.0, 0.0, -0.12, -0.20)},
			"strike": {"wings": Vector3(0.0, 48.0, -14.0), "upper": Vector3(44.0, 0.0, 0.0), "jaw": Vector3(20.0, 0.0, 0.0), "body": Vector4(0.0, 0.0, -0.10, 0.18)},
		},
		"cast": {
			"wind_up": {"wings": Vector3(0.0, -14.0, -26.0), "upper": Vector3(-12.0, 0.0, 0.0), "body": Vector4(0.0, 0.0, -0.10, -0.06)},
			"strike": {"wings": Vector3(0.0, 0.0, 26.0), "upper": Vector3(-34.0, 0.0, 0.0), "jaw": Vector3(28.0, 0.0, 0.0), "body": Vector4(0.0, 0.0, 0.08, 0.0)},
		},
	}
