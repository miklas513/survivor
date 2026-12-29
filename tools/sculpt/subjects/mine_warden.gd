extends "res://tools/sculpt/parts/golem.gd"

const IRON := Color(0.30, 0.28, 0.27)
const EDGE := Color(0.62, 0.60, 0.56)
const WOOD := Color(0.34, 0.22, 0.13)
const LAMP := Color(1.0, 0.62, 0.18)
const HAFT_FOOT := Vector3(0.52, 0.36, 0.20)
const HAFT_HEAD := Vector3(0.66, 2.02, 0.10)


func _init() -> void:
	rock = Color(0.345, 0.160, 0.108)
	shade = Color(0.215, 0.125, 0.105)
	pale = Color(0.400, 0.275, 0.205)
	core = Color(0.050, 0.036, 0.030)
	crystal = Color(0.085, 0.315, 0.450)
	glow = LAMP
	size = 1.75
	crystal_length = 0.55
	arm_reach = 0.90
	triangles = 2400


func build(s: Sculpture) -> void:
	super(s)
	s.texture_size = 512
	_add_belt(s)
	_add_armor(s)
	_add_lantern(s)
	_add_pickaxe(s)


func add_head(s: Sculpture) -> void:
	super(s)
	s.refine(1.3)
	s.paint(Surface.METAL, IRON)
	s.melt(0.006)
	s.egg(Vector3(0.0, 1.715, 0.25), Vector3(0.205, 0.115, 0.215))
	s.limb(Vector3(-0.23, 1.690, 0.27), Vector3(0.23, 1.690, 0.27), 0.042, 0.042, 0.5, Vector3.UP)
	s.melt(0.0)
	s.hoop(Vector3(0.0, 1.690, 0.25), Vector2(0.235, 0.250), 0.022)
	s.block(Vector3(0.0, 1.505, 0.455), Vector3(0.27, 0.145, 0.045), Vector3(10.0, 0.0, 0.0), 0.85, 0.01)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for slit in 4:
			s.block(Vector3(0.050 * (slit - 1.5), 1.505, 0.475), Vector3(0.016, 0.095, 0.05))
	)
	s.refine(1.0)


func add_forearm(s: Sculpture, side: float) -> void:
	var wrist := Vector3(0.500 * side, 0.775, 0.085)
	s.paint(Surface.METAL, RUST)
	s.refine(1.35)
	s.hoop(wrist, Vector2(0.148, 0.165), 0.038, Vector3(-14.0, 0.0, 0.0))
	s.hoop(Vector3(0.490 * side, 1.02, 0.02), Vector2(0.145, 0.155), 0.036, Vector3(-10.0, 0.0, 0.0))
	_add_chain(s, wrist + Vector3(0.05 * side, -0.03, -0.17), 4 if side < 0.0 else 3)
	s.refine(1.0)


func _add_belt(s: Sculpture) -> void:
	s.paint(Surface.METAL, RUST)
	s.hoop(Vector3(0.0, 0.79, 0.01), Vector2(0.285, 0.225), 0.040)
	_add_chain(s, Vector3(0.20, 0.76, 0.215), 3)


func _add_chain(s: Sculpture, top: Vector3, links: int) -> void:
	s.paint(Surface.METAL, RUST)
	for link in links:
		s.hoop(top - Vector3.UP * 0.085 * link, Vector2(0.052, 0.052), 0.020, Vector3(90.0, 0.0, 0.0) if link % 2 == 0 else Vector3(0.0, 0.0, 90.0))


func _add_armor(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	s.block(Vector3(-0.285, 1.625, -0.03), Vector3(0.36, 0.035, 0.40), Vector3(-6.0, 24.0, 12.0), 0.86, 0.008)
	s.block(Vector3(-0.455, 1.545, 0.035), Vector3(0.040, 0.15, 0.36), Vector3(-6.0, 24.0, 12.0), 1.0, 0.008)
	s.paint(Surface.METAL, EDGE)
	for rivet in 4:
		s.egg(Vector3(-0.285, 1.625, -0.03) + Vector3(0.12 * (1.0 if rivet % 2 == 0 else -1.0), 0.02, 0.13 * (1.0 if rivet < 2 else -1.0)).rotated(Vector3.UP, 0.42), Vector3.ONE * 0.024)


func _add_lantern(s: Sculpture) -> void:
	var place := Vector3(-0.20, 0.72, 0.30)
	s.paint(Surface.METAL, IRON)
	s.hoop(place + Vector3.UP * 0.095, Vector2(0.056, 0.056), 0.014)
	s.hoop(place - Vector3.UP * 0.085, Vector2(0.060, 0.060), 0.018)
	s.limb(place + Vector3.UP * 0.10, place + Vector3.UP * 0.17, 0.050, 0.012)
	for bar in 4:
		var way := Vector3(cos(TAU * bar / 4.0), 0.0, sin(TAU * bar / 4.0)) * 0.058
		s.limb(place + way - Vector3.UP * 0.085, place + way + Vector3.UP * 0.095, 0.011, 0.011)
	s.paint(Surface.GLOW, LAMP)
	s.egg(place, Vector3(0.036, 0.064, 0.036))


func _add_pickaxe(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING)
	s.paint(Surface.BARK, WOOD)
	s.limb(HAFT_FOOT, HAFT_HEAD, 0.036, 0.040)
	s.paint(Surface.METAL, IRON)
	s.block(HAFT_HEAD - Vector3.UP * 0.06, Vector3(0.13, 0.17, 0.15), Vector3(-3.0, 0.0, -5.0), 1.0, 0.015)
	s.paint(Surface.METAL, EDGE)
	for side in SIDES:
		var middle := HAFT_HEAD - Vector3.UP * 0.05
		s.path([middle + Vector3(0.0, 0.0, 0.05 * side), middle + Vector3(0.0, -0.02, 0.27 * side), middle + Vector3(0.0, -0.15, 0.50 * side)], [0.056, 0.044, 0.007], 0.75)
	s.stop_moving()


func get_look() -> Dictionary:
	return {"brightness": 1.65, "rim_strength": 0.5, "rim_color": Color(0.70, 0.62, 0.55), "eye_glow": 1.8}
