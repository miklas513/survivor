extends "res://tools/sculpt/parts/rotten_tree.gd"

const CAP := Color(0.40, 0.15, 0.05)
const CAP_EDGE := Color(0.62, 0.44, 0.22)
const SKULL := Color(0.72, 0.64, 0.47)
const ROPE := Color(0.42, 0.34, 0.22)
const STONE := Color(0.40, 0.41, 0.38)
const IRON := Color(0.30, 0.22, 0.17)
const FUNGI: Array[Array] = [
	[Vector3(0.250, 1.200, 0.140), 0.170], [Vector3(0.275, 1.045, 0.060), 0.130], [Vector3(-0.230, 1.080, 0.160), 0.150],
	[Vector3(-0.330, 1.560, 0.130), 0.120], [Vector3(-0.100, 1.180, -0.250), 0.190], [Vector3(0.130, 1.420, -0.290), 0.160], [Vector3(0.360, 1.840, 0.050), 0.150],
]
const HANGING: Array[Vector3] = [Vector3(0.530, 2.150, 0.120), Vector3(-0.560, 2.120, 0.060), Vector3(-0.240, 1.980, 0.280)]

const VEINS: Array[Array] = [
	[Vector3(0.050, 1.905, 0.150), Vector3(0.090, 1.800, 0.240), Vector3(0.060, 1.720, 0.300)],
	[Vector3(-0.150, 1.200, 0.190), Vector3(-0.060, 1.080, 0.245), Vector3(-0.090, 0.930, 0.230)],
	[Vector3(0.130, 1.260, 0.200), Vector3(0.070, 1.140, 0.240), Vector3(0.110, 0.980, 0.225)],
]

func _init() -> void:
	bark = Color(0.27, 0.21, 0.165)
	dark_bark = Color(0.155, 0.12, 0.10)
	moss = Color(0.18, 0.19, 0.08)
	glow = Color(1.0, 0.44, 0.07)
	size = 1.42
	triangles = 2400


func build(s: Sculpture) -> void:
	super(s)
	s.texture_size = 512


func add_extras(s: Sculpture) -> void:
	for fungus in FUNGI:
		_add_fungus(s, fungus[0], fungus[1])
	for place in HANGING:
		s.paint(Surface.LEATHER, ROPE)
		s.limb(place + Vector3.UP * 0.10, place + Vector3.UP * 0.34, 0.013, 0.013)
		_add_skull(s, place, 0.078)
	_add_grave(s)
	s.paint(Surface.GLOW, glow)
	for vein in VEINS:
		s.path([vein[0], vein[1], vein[2]], [0.006, 0.022, 0.005])


func add_hand_extras(s: Sculpture, side: float) -> void:
	if side > 0.0:
		_add_fungus(s, Vector3(0.665, 1.250, -0.05), 0.110)
		return
	s.paint(Surface.METAL, IRON)
	s.hoop(Vector3(-0.607, 0.860, 0.105), Vector2(0.118, 0.118), 0.030, Vector3(-24.0, 0.0, 0.0))
	for link in 3:
		s.hoop(Vector3(-0.690, 0.770 - 0.115 * link, 0.105), Vector2(0.040, 0.062), 0.017, Vector3(90.0 if link % 2 == 0 else 0.0, 0.0, 90.0))


func _add_fungus(s: Sculpture, place: Vector3, wide: float) -> void:
	s.melt(0.010)
	s.paint(Surface.LEATHER, CAP)
	s.egg(place, Vector3(wide, wide * 0.30, wide * 0.92))
	s.paint(Surface.BONE, CAP_EDGE)
	s.egg(place - Vector3.UP * wide * 0.14, Vector3(wide * 1.03, wide * 0.16, wide * 0.95))
	s.melt(0.0)


func _add_skull(s: Sculpture, place: Vector3, wide: float) -> void:
	s.paint(Surface.BONE, SKULL)
	s.melt(0.010)
	s.egg(place, Vector3(wide, wide * 1.02, wide * 1.08))
	s.egg(place + Vector3(0.0, -wide * 0.90, wide * 0.25), Vector3.ONE * wide * 0.62)
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(place + Vector3(wide * 0.42 * side, -wide * 0.06, wide * 0.92), Vector3.ONE * wide * 0.30)
	)
	s.melt(0.0)


func _add_grave(s: Sculpture) -> void:
	s.paint(Surface.STONE, STONE, 0.7)
	s.limb(Vector3(-0.140, 1.720, -0.180), Vector3(-0.300, 2.260, -0.330), 0.062, 0.050, 0.55)
	s.limb(Vector3(-0.440, 2.010, -0.250), Vector3(-0.090, 2.110, -0.290), 0.046, 0.046, 0.60)


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 1.0, "rim_color": Color(0.74, 0.76, 0.56), "eye_glow": 1.8}
