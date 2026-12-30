extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const SCALE := Color(0.120, 0.200, 0.185)
const DARK_SCALE := Color(0.070, 0.110, 0.108)
const PLATE := Color(0.46, 0.35, 0.18)
const FIN := Color(0.50, 0.13, 0.05)
const HORN := Color(0.56, 0.47, 0.32)
const CLAW := Color(0.15, 0.12, 0.11)
const TOOTH := Color(0.86, 0.78, 0.58)
const GUM := Color(0.40, 0.08, 0.08)
const HOLLOW := Color(0.05, 0.02, 0.02)
const FLESH := Color(0.48, 0.17, 0.14)
const WOOD := Color(0.38, 0.28, 0.18)
const IRON := Color(0.36, 0.28, 0.23)
const WEED := Color(0.20, 0.23, 0.08)
const EYE := Color(1.0, 0.80, 0.16)
const HIP_HEIGHT := 0.95
const LEG_SWING := 0.40
const NECK_HEIGHT := 1.30
const NECK_RADII: Array[float] = [0.330, 0.225, 0.170, 0.135]
const TAIL: Array[Vector3] = [Vector3(0.0, 0.95, -0.85), Vector3(0.20, 0.72, -1.55), Vector3(0.62, 0.42, -2.15), Vector3(1.20, 0.26, -2.45), Vector3(1.82, 0.34, -2.30)]
const TAIL_RADII: Array[float] = [0.440, 0.300, 0.190, 0.120, 0.030]
const NECKS: Array[Dictionary] = [
	{"path": [Vector3(0.0, 1.25, 0.15), Vector3(-0.08, 2.05, 0.10), Vector3(0.10, 2.80, 0.18), Vector3(0.04, 3.32, 0.55)], "turn": Vector3(16.0, 4.0, 0.0), "size": 1.38, "sway": 0.05, "jaw": 0.34},
	{"path": [Vector3(-0.34, 1.20, 0.18), Vector3(-1.00, 1.72, 0.22), Vector3(-1.22, 2.36, 0.10), Vector3(-1.52, 2.78, 0.42)], "turn": Vector3(20.0, -26.0, 6.0), "size": 1.26, "sway": -0.06, "jaw": 0.20},
	{"path": [Vector3(0.34, 1.20, 0.18), Vector3(1.02, 1.58, 0.16), Vector3(1.42, 2.14, -0.02), Vector3(1.72, 2.52, 0.32)], "turn": Vector3(8.0, 30.0, -8.0), "size": 1.26, "sway": 0.07, "jaw": 0.42},
	{"path": [Vector3(-0.36, 1.05, 0.42), Vector3(-0.92, 1.30, 0.95), Vector3(-0.98, 1.78, 1.25), Vector3(-0.90, 1.86, 1.62)], "turn": Vector3(26.0, -10.0, 0.0), "size": 1.18, "sway": 0.05, "jaw": 0.38},
	{"path": [Vector3(0.36, 1.05, 0.42), Vector3(0.90, 1.12, 0.98), Vector3(1.10, 1.46, 1.34), Vector3(0.98, 1.50, 1.74)], "turn": Vector3(14.0, 14.0, 5.0), "size": 1.18, "sway": -0.05, "jaw": 0.24},
]


func build(s: Sculpture) -> void:
	s.cell = 0.0265
	s.triangles = 3300
	s.texture_size = 512
	s.bob_with_steps()
	_add_body(s)
	_add_wounds(s)
	for neck in NECKS:
		_add_neck(s, neck)
	for side in SIDES:
		_add_leg(s, side, 0.42, LEG_SWING * side)
		_add_leg(s, side, -0.70, -LEG_SWING * side)


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 1.0, "rim_color": Color(0.72, 0.78, 0.56), "eye_glow": 2.0}


func _add_body(s: Sculpture) -> void:
	s.paint(Surface.SCALES, SCALE)
	s.melt(0.08)
	s.egg(Vector3(0.0, 1.05, -0.40), Vector3(0.640, 0.520, 0.780))
	s.egg(Vector3(0.0, 1.12, 0.20), Vector3(0.620, 0.500, 0.500))
	s.path(TAIL, TAIL_RADII)
	s.melt(0.02)
	s.paint(Surface.LEATHER, PLATE)
	for plate in 4:
		s.egg(Vector3(0.0, 0.96 - 0.13 * plate, 0.62 - 0.05 * plate), Vector3(0.400 - 0.030 * plate, 0.100, 0.130), Vector3(-20.0, 0.0, 0.0))
	s.melt(0.0)
	for spike in 9:
		var share := spike / 8.0
		var root := Vector3(0.0, 1.52, -0.30)
		if spike > 2:
			var step := (spike - 3) * 0.62
			var index := mini(int(step), TAIL.size() - 2)
			root = TAIL[index].lerp(TAIL[index + 1], step - index) + Vector3.UP * lerpf(TAIL_RADII[index], TAIL_RADII[index + 1], step - index) * 0.8
		else:
			root += Vector3(0.0, -0.02 * spike * spike, -0.26 * spike)
		s.paint(Surface.BONE, HORN.darkened(0.12 * (spike % 3)))
		s.blade(root - Vector3.UP * 0.06, root + Vector3(0.0, 0.40 - 0.26 * share, -0.20 + 0.10 * share), 0.190 - 0.09 * share, 0.055, Vector3.RIGHT, 0.9)
	s.paint(Surface.MOSS, WEED, 1.6)
	for strand: Array in [[Vector3(-0.52, 1.36, -0.40), Vector3(-0.18, -0.70, -0.05)], [Vector3(0.50, 1.34, -0.62), Vector3(0.18, -0.62, -0.08)], [Vector3(0.10, 1.36, -1.00), Vector3(0.16, -0.72, -0.26)]]:
		var root: Vector3 = strand[0]
		var way: Vector3 = strand[1]
		s.path([root, root + way * 0.5, root + way], [0.120, 0.085, 0.012], 0.4, Vector3(root.x, 0.0, root.z))


func _add_neck(s: Sculpture, neck: Dictionary) -> void:
	var line: Array[Vector3] = []
	line.assign(neck.path)
	s.swing_from(NECK_HEIGHT, neck.sway, line[0].z)
	s.paint(Surface.SCALES, SCALE)
	s.melt(0.05)
	s.path(line, NECK_RADII)
	s.melt(0.010)
	for index in line.size() - 1:
		var along := (line[index + 1] - line[index]).normalized()
		var front := (Vector3.BACK - along * along.z).normalized()
		if front.y > 0.0 and absf(along.y) < 0.75:
			front = (Vector3.DOWN - along * -along.y).normalized()
		for step in 2:
			var share := 0.25 + 0.5 * step
			var wide := lerpf(NECK_RADII[index], NECK_RADII[index + 1], share)
			var place := line[index].lerp(line[index + 1], share)
			s.paint(Surface.LEATHER, PLATE.darkened(0.08 * step))
			s.limb(place + front * wide * 0.62 - along * wide * 0.42, place + front * wide * 0.62 + along * wide * 0.42, wide * 0.62, wide * 0.50)
			if index == 0 and step == 0:
				continue
			s.paint(Surface.BONE, FIN if step == 0 else FIN.darkened(0.25))
			var root := place - front * wide * 0.82
			s.blade(root + front * 0.04, root - front * wide * 1.75 + along * -0.16, 0.250, 0.052, front.cross(along), 0.85)
	s.melt(0.0)
	_add_head(s, line[3], neck)
	s.stop_moving()


func _add_head(s: Sculpture, place: Vector3, neck: Dictionary) -> void:
	var turn := Basis.from_euler((neck.turn as Vector3) * PI / 180.0)
	s.place(Transform3D(turn * Basis.from_scale(Vector3.ONE * float(neck.size)), place))
	var gape: float = neck.jaw
	s.refine(1.5)
	s.paint(Surface.SCALES, SCALE.lightened(0.14))
	s.melt(0.028)
	s.limb(Vector3(0.0, 0.030, 0.180), Vector3(0.0, 0.020, -0.040), 0.158, 0.150)
	s.limb(Vector3(0.0, -0.035, 0.560), Vector3(0.0, 0.030, 0.200), 0.080, 0.138)
	for side in SIDES:
		s.limb(Vector3(0.045 * side, 0.030, 0.560), Vector3(0.130 * side, 0.120, 0.180), 0.034, 0.052)
	s.paint(Surface.LEATHER, PLATE.darkened(0.12))
	var chin := Vector3(0.0, -0.090 - gape * 0.46, 0.500 - gape * 0.16)
	s.limb(chin, Vector3(0.0, -0.090, 0.060), 0.056, 0.110)
	s.melt(0.006)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.132 * side, 0.070, 0.262), Vector3(0.044, 0.032, 0.056), Vector3(14.0, 0.0, 18.0 * side))
	)
	s.melt(0.0)
	s.paint(Surface.SKIN, GUM, 0.3)
	s.limb(chin * 0.72 + Vector3(0.0, 0.050, 0.030), Vector3(0.0, -0.050, 0.120), 0.034, 0.080, 0.7)
	s.paint(Surface.GLOW, EYE)
	for side in SIDES:
		s.egg(Vector3(0.132 * side, 0.070, 0.256), Vector3(0.034, 0.024, 0.038))
	s.paint(Surface.BONE, TOOTH)
	for side in SIDES:
		for tooth in 4:
			var share := tooth / 3.0
			var upper := Vector3(lerpf(0.045, 0.118, share) * side, lerpf(-0.080, -0.060, share), lerpf(0.600, 0.270, share))
			s.limb(upper, upper + Vector3(0.006 * side, -0.130 + 0.060 * share, 0.010), 0.024, 0.003)
		var lower := chin + Vector3(0.034 * side, 0.020, 0.0)
		s.limb(lower, lower + Vector3(0.010 * side, 0.120, 0.020), 0.022, 0.003)
	_add_crest(s)
	s.refine(1.0)
	s.reset_place()


func _add_crest(s: Sculpture) -> void:
	for side in SIDES:
		s.paint(Surface.BONE, HORN)
		s.path([Vector3(0.095 * side, 0.130, 0.040), Vector3(0.170 * side, 0.260, -0.120), Vector3(0.190 * side, 0.330, -0.340)], [0.058, 0.044, 0.005])
		s.paint(Surface.BONE, FIN)
		s.blade(Vector3(0.100 * side, -0.010, 0.020), Vector3(0.370 * side, 0.060, -0.230), 0.210, 0.050, Vector3(0.3 * side, 0.0, 1.0), 0.8)
	s.paint(Surface.BONE, FIN)
	s.blade(Vector3(0.0, 0.110, 0.120), Vector3(0.0, 0.330, -0.150), 0.200, 0.050, Vector3.RIGHT, 0.85)


func _add_wounds(s: Sculpture) -> void:
	s.paint(Surface.SKIN, FLESH, 0.4)
	for cut in 3:
		var from := Vector3(0.600, 1.300 - 0.03 * cut, -0.20 - 0.16 * cut)
		s.path([from, from + Vector3(0.055, -0.180, -0.05), from + Vector3(0.020, -0.360, -0.06)], [0.014, 0.034, 0.008])
	s.paint(Surface.BARK, WOOD, 0.7)
	s.limb(Vector3(-0.300, 1.380, -0.450), Vector3(-0.660, 2.080, -0.900), 0.034, 0.030)
	s.limb(Vector3(0.260, 1.400, -0.620), Vector3(0.560, 1.900, -1.020), 0.028, 0.026)
	s.paint(Surface.METAL, IRON)
	s.limb(Vector3(-0.310, 1.400, -0.460), Vector3(-0.390, 1.560, -0.560), 0.060, 0.045)


func _add_leg(s: Sculpture, side: float, depth: float, swing: float) -> void:
	s.swing_from(HIP_HEIGHT, swing, depth)
	var is_front := depth > 0.0
	var knee := Vector3(0.930 * side, 0.620, depth + (-0.05 if is_front else 0.20))
	var foot := Vector3(0.880 * side, 0.100, depth + (0.18 if is_front else -0.02))
	s.paint(Surface.SCALES, SCALE.darkened(0.10))
	s.melt(0.05)
	s.limb(Vector3(0.440 * side, 0.980, depth), knee, 0.290, 0.165)
	s.paint(Surface.SCALES, DARK_SCALE)
	s.limb(knee, foot, 0.155, 0.105)
	s.melt(0.02)
	for toe in 3:
		var angle := 0.55 * (toe - 1) + 0.25 * side
		var way := Vector3(sin(angle), 0.0, cos(angle))
		s.paint(Surface.SCALES, DARK_SCALE)
		s.limb(foot, foot + way * 0.260 - Vector3.UP * 0.040, 0.095, 0.060)
		s.paint(Surface.BONE, CLAW)
		s.limb(foot + way * 0.260 - Vector3.UP * 0.030, foot + way * 0.430 - Vector3.UP * 0.090, 0.050, 0.005)
	s.melt(0.0)
	s.paint(Surface.BONE, HORN.darkened(0.2))
	s.limb(knee, knee + Vector3(0.120 * side, 0.150, -0.130), 0.060, 0.006)
	s.stop_moving()


func get_strikes() -> Dictionary:
	var pose := {"wind_up": {"body": Vector4(-26.0, 0.0, 0.0, 0.0)}, "strike": {"body": Vector4(26.0, 0.0, 0.0, 0.0)}}
	return {"bends_between": Vector2(1.0, 3.2), "sway": 0.25, "blow": pose, "charge": pose, "cast": pose}
