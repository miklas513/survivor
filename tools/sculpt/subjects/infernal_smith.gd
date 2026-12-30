extends "res://tools/sculpt/parts/golem.gd"

const IRON := Color(0.29, 0.28, 0.29)
const EDGE := Color(0.42, 0.39, 0.37)
const BRASS := Color(0.46, 0.31, 0.13)
const HIDE := Color(0.25, 0.145, 0.085)
const WOOD := Color(0.24, 0.15, 0.10)
const FIRE := Color(1.0, 0.46, 0.10)
const HAFT_FOOT := Vector3(0.50, 0.30, 0.22)
const HAFT_HEAD := Vector3(0.64, 1.98, 0.14)
const BARS := 5


func _init() -> void:
	rock = Color(0.285, 0.170, 0.115)
	shade = Color(0.170, 0.105, 0.080)
	pale = Color(0.345, 0.215, 0.145)
	core = Color(0.045, 0.030, 0.026)
	glow = Color(1.0, 0.60, 0.16)
	size = 1.76
	arm_reach = 0.90
	triangles = 2400


func build(s: Sculpture) -> void:
	super(s)
	s.texture_size = 512
	_add_apron(s)
	_add_chimneys(s)
	_add_hammer(s)


func add_chest(s: Sculpture) -> void:
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.block(Vector3(0.0, 1.210, 0.270), Vector3(0.360, 0.290, 0.240), Vector3.ZERO, 0.82, 0.03)
	)
	s.paint(Surface.FLAME, FIRE)
	s.egg(Vector3(0.0, 1.180, 0.165), Vector3(0.170, 0.130, 0.060))
	s.paint(Surface.METAL, IRON)
	s.block(Vector3(0.0, 1.385, 0.300), Vector3(0.460, 0.065, 0.110), Vector3(-6.0, 0.0, 0.0), 0.95, 0.012)
	s.block(Vector3(0.0, 1.045, 0.300), Vector3(0.460, 0.065, 0.110), Vector3(6.0, 0.0, 0.0), 1.0, 0.012)
	for bar in BARS:
		var across := 0.076 * (bar - 2)
		s.limb(Vector3(across, 1.050, 0.315), Vector3(across * 0.9, 1.380, 0.315), 0.019, 0.019)


func add_head(s: Sculpture) -> void:
	super(s)
	s.refine(1.4)
	s.paint(Surface.METAL, IRON)
	s.melt(0.006)
	s.egg(Vector3(0.0, 1.690, 0.250), Vector3(0.200, 0.150, 0.215))
	s.block(Vector3(0.0, 1.565, 0.430), Vector3(0.300, 0.270, 0.060), Vector3(8.0, 0.0, 0.0), 0.92, 0.02)
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.block(Vector3(0.0, 1.620, 0.460), Vector3(0.240, 0.040, 0.100))
		for slit in 4:
			s.block(Vector3(0.050 * (slit - 1.5), 1.500, 0.465), Vector3(0.018, 0.080, 0.070))
	)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.062 * side, 1.620, 0.405), Vector3(0.036, 0.014, 0.018))
	s.paint(Surface.METAL, BRASS)
	s.hoop(Vector3(0.0, 1.700, 0.250), Vector2(0.212, 0.226), 0.024)
	s.paint(Surface.BONE, EDGE)
	for side in SIDES:
		s.path([Vector3(0.180 * side, 1.730, 0.240), Vector3(0.310 * side, 1.790, 0.260), Vector3(0.350 * side, 1.930, 0.330)], [0.056, 0.046, 0.005])
	s.refine(1.0)


func add_forearm(s: Sculpture, side: float) -> void:
	s.paint(Surface.METAL, BRASS)
	s.hoop(Vector3(0.500 * side, 0.790, 0.085), Vector2(0.150, 0.166), 0.040, Vector3(-14.0, 0.0, 0.0))
	s.paint(Surface.METAL, IRON)
	s.hoop(Vector3(0.492 * side, 0.960, 0.040), Vector2(0.148, 0.160), 0.030, Vector3(-12.0, 0.0, 0.0))


func _add_apron(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.30)
	s.paint(Surface.LEATHER, HIDE)
	s.block(Vector3(0.0, 0.640, 0.300), Vector3(0.500, 0.640, 0.045), Vector3(-7.0, 0.0, 0.0), 0.80, 0.012)
	s.stop_moving()
	s.paint(Surface.METAL, BRASS)
	s.hoop(Vector3(0.0, 0.885, 0.010), Vector2(0.300, 0.265), 0.036)
	s.egg(Vector3(0.0, 0.880, 0.285), Vector3(0.075, 0.070, 0.036))
	s.paint(Surface.METAL, EDGE)
	s.limb(Vector3(-0.190, 0.830, 0.330), Vector3(-0.230, 0.500, 0.365), 0.022, 0.018)
	s.limb(Vector3(-0.140, 0.830, 0.330), Vector3(-0.120, 0.500, 0.365), 0.022, 0.018)


func _add_chimneys(s: Sculpture) -> void:
	for pipe: Array in [[Vector3(-0.200, 1.480, -0.200), Vector3(-0.300, 2.130, -0.330), 0.105], [Vector3(0.140, 1.480, -0.230), Vector3(0.200, 1.900, -0.350), 0.085]]:
		var from: Vector3 = pipe[0]
		var to: Vector3 = pipe[1]
		var wide: float = pipe[2]
		var way := (to - from).normalized()
		s.paint(Surface.METAL, IRON)
		s.limb(from, to, wide, wide * 0.92)
		s.paint(Surface.METAL, BRASS)
		var tilt := Vector3(rad_to_deg(asin(way.z)), 0.0, rad_to_deg(-asin(way.x)))
		for ring in 2:
			s.hoop(from.lerp(to, 0.45 + 0.50 * ring), Vector2(wide, wide) * 1.05, 0.026, tilt)
		s.paint(Surface.VOID, HOLLOW)
		s.carve(func() -> void:
			s.limb(to - way * 0.05, to + way * 0.20, wide * 0.66, wide * 0.72)
		)
		s.paint(Surface.FLAME, FIRE)
		s.egg(to - way * 0.070, Vector3.ONE * wide * 0.62)


func _add_hammer(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	s.paint(Surface.BARK, WOOD, 0.3)
	s.limb(HAFT_FOOT, HAFT_HEAD, 0.040, 0.044)
	s.paint(Surface.METAL, IRON)
	s.block(HAFT_HEAD, Vector3(0.300, 0.310, 0.580), Vector3(-5.0, 0.0, -5.0), 1.0, 0.030)
	s.paint(Surface.METAL, EDGE)
	for side in SIDES:
		s.block(HAFT_HEAD + Vector3(0.0, 0.025 * side, 0.290 * side), Vector3(0.340, 0.350, 0.090), Vector3(-5.0, 0.0, -5.0), 1.0, 0.020)
	s.paint(Surface.FLAME, FIRE)
	s.block(HAFT_HEAD + Vector3(0.0, 0.155, 0.0), Vector3(0.120, 0.030, 0.340), Vector3(-5.0, 0.0, -5.0))
	s.stop_moving()


func get_look() -> Dictionary:
	return {"brightness": 1.75, "rim_strength": 0.7, "rim_color": Color(0.94, 0.66, 0.46), "eye_glow": 1.9}
