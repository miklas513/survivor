extends "res://tools/sculpt/parts/armored_knight.gd"

const HOOD := Color(0.13, 0.11, 0.12)
const SKIN := Color(0.48, 0.36, 0.32)
const WOOD := Color(0.24, 0.16, 0.11)
const BLOOD := Color(0.30, 0.03, 0.03)


func _init() -> void:
	steel = Color(0.22, 0.21, 0.24)
	trim = Color(0.36, 0.25, 0.15)
	cloth = Color(0.34, 0.05, 0.05)
	glow = Color(1.0, 0.18, 0.10)
	size = 1.72
	triangles = 2400
	arm_swing = 0.24
	leg_swing = 0.42


func build(s: Sculpture) -> void:
	super(s)
	s.texture_size = 512


func add_head(s: Sculpture) -> void:
	s.refine(1.3)
	s.paint(Surface.LEATHER, HOOD)
	s.melt(0.03)
	s.egg(Vector3(0.0, 1.655, 0.045), Vector3(0.132, 0.165, 0.145))
	s.limb(Vector3(0.0, 1.76, 0.02), Vector3(0.0, 2.02, -0.05), 0.110, 0.012)
	s.skirt(Vector3(0.0, 1.40, 0.02), Vector3(0.0, 1.58, 0.03), 0.250, 0.120, 0.85, Vector2(6.0, 0.03))
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.050 * side, 1.675, 0.185), Vector3(0.032, 0.020, 0.040), Vector3(0.0, 0.0, 16.0 * side))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.050 * side, 1.674, 0.157), Vector3(0.017, 0.010, 0.012), Vector3(0.0, 0.0, 16.0 * side))
	s.paint(Surface.LEATHER, trim)
	s.limb(Vector3(0.0, 1.62, 0.190), Vector3(0.0, 1.45, 0.200), 0.010, 0.010)
	for stitch in 4:
		var place := Vector3(0.0, 1.60 - 0.04 * stitch, 0.196)
		s.limb(place - Vector3(0.026, 0.0, 0.0), place + Vector3(0.026, 0.008, 0.0), 0.007, 0.007)
	s.refine(1.0)


func add_weapons(s: Sculpture) -> void:
	_add_chain(s)
	_add_great_axe(s)


func _add_chain(s: Sculpture) -> void:
	s.paint(Surface.METAL, trim)
	for link in 6:
		var share := link / 5.0
		var place := Vector3(lerpf(-0.25, 0.20, share), lerpf(1.44, 1.08, share), 0.195 - 0.05 * absf(share - 0.5))
		s.hoop(place, Vector2(0.050, 0.036), 0.020, Vector3(90.0, 0.0, 40.0 + 90.0 * (link % 2)))


func _add_great_axe(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing)
	var way := Vector3(0.14, 0.93, 0.30).normalized()
	var facing := Vector3(0.0, -0.31, 0.95)
	s.paint(Surface.BARK, WOOD, 0.5)
	s.limb(HAND - way * 0.62, HAND + way * 0.94, 0.028, 0.030)
	s.paint(Surface.METAL, trim)
	s.egg(HAND - way * 0.64, Vector3.ONE * 0.042)
	s.limb(HAND + way * 0.92, HAND + way * 1.14, 0.030, 0.005)
	var head := HAND + way * 0.74
	s.paint(Surface.METAL, steel)
	s.block(head, Vector3(0.11, 0.19, 0.095), Vector3(18.0, 0.0, -8.0))
	for side in SIDES:
		var out := Vector3(side, -0.12 * side, 0.0).normalized()
		var reach := 1.0 if side > 0.0 else 0.72
		s.paint(Surface.METAL, steel)
		s.limb(head, head + out * 0.25 * reach, 0.070, 0.250 * reach, 0.13, facing)
		s.paint(Surface.METAL, blade)
		s.path(
			[head + out * 0.20 * reach + way * 0.35 * reach, head + out * 0.35 * reach + way * 0.13 * reach,
			head + out * 0.35 * reach - way * 0.13 * reach, head + out * 0.20 * reach - way * 0.33 * reach],
			[0.008, 0.056, 0.056, 0.008], 0.42, facing
		)
	s.paint(Surface.VOID, BLOOD)
	s.egg(head + Vector3(0.34, -0.10, 0.012), Vector3(0.034, 0.075, 0.026))
	s.stop_moving()


func get_look() -> Dictionary:
	return {"brightness": 1.65, "rim_strength": 1.0, "eye_glow": 1.4}
