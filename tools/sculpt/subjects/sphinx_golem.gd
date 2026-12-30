extends "res://tools/sculpt/parts/golem.gd"

const GOLD := Color(0.60, 0.40, 0.13)
const LAPIS := Color(0.045, 0.105, 0.320)
const FACE := Color(0.30, 0.29, 0.30)
const CLAW := Color(0.52, 0.42, 0.26)


func _init() -> void:
	rock = Color(0.190, 0.180, 0.200)
	shade = Color(0.145, 0.140, 0.165)
	pale = Color(0.300, 0.275, 0.270)
	core = Color(0.045, 0.040, 0.045)
	glow = Color(0.34, 0.98, 0.80)
	growth = 0.0
	size = 1.78
	arm_reach = 0.94
	triangles = 2400


func build(s: Sculpture) -> void:
	super(s)
	s.texture_size = 512
	_add_wings(s)


func _paint_slab(s: Sculpture, color: Color) -> void:
	s.paint(Surface.STONE, color, 0.35)


func add_chest(s: Sculpture) -> void:
	s.paint(Surface.METAL, GOLD)
	for ring in 2:
		s.path(
			[Vector3(-0.33 + 0.06 * ring, 1.46, 0.17), Vector3(-0.17, 1.33 - 0.07 * ring, 0.315), Vector3(0.0, 1.27 - 0.09 * ring, 0.340), Vector3(0.17, 1.33 - 0.07 * ring, 0.325), Vector3(0.33 - 0.06 * ring, 1.46, 0.17)],
			[0.018, 0.025, 0.028, 0.025, 0.018]
		)
	s.paint(Surface.GLOW, glow)
	s.egg(Vector3(0.0, 1.225, 0.350), Vector3(0.040, 0.052, 0.024))


func add_head(s: Sculpture) -> void:
	s.refine(1.6)
	s.paint(Surface.STONE, FACE, 0.3)
	s.melt(0.020)
	s.egg(Vector3(0.0, 1.700, 0.230), Vector3(0.150, 0.190, 0.165))
	s.egg(Vector3(0.0, 1.575, 0.275), Vector3(0.105, 0.090, 0.110))
	s.limb(Vector3(0.0, 1.740, 0.385), Vector3(0.0, 1.655, 0.415), 0.020, 0.034)
	for side in SIDES:
		s.limb(Vector3(0.020 * side, 1.775, 0.385), Vector3(0.115 * side, 1.770, 0.330), 0.022, 0.018)
	s.melt(0.006)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.062 * side, 1.728, 0.385), Vector3(0.040, 0.021, 0.036), Vector3(0.0, 0.0, 12.0 * side))
		s.egg(Vector3(0.0, 1.578, 0.385), Vector3(0.056, 0.011, 0.040))
		s.block(Vector3(0.135, 1.640, 0.360), Vector3(0.10, 0.16, 0.10), Vector3(12.0, 30.0, 24.0))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.060 * side, 1.727, 0.360), Vector3(0.024, 0.013, 0.014))
	s.paint(Surface.METAL, GOLD)
	s.block(Vector3(0.0, 1.455, 0.375), Vector3(0.070, 0.20, 0.070), Vector3(-8.0, 0.0, 0.0), 0.8)
	s.path([Vector3(0.0, 1.880, 0.330), Vector3(0.0, 1.985, 0.410), Vector3(0.0, 2.050, 0.350), Vector3(0.0, 2.120, 0.400)], [0.026, 0.036, 0.024, 0.030])
	_add_nemes(s)
	s.refine(1.0)


func _add_nemes(s: Sculpture) -> void:
	for stripe in 6:
		var share := stripe / 5.0
		var is_gold := stripe % 2 == 0
		s.paint(Surface.METAL if is_gold else Surface.STONE, GOLD if is_gold else LAPIS, 0.3)
		s.hoop(Vector3(0.0, 1.830 + 0.045 * sin(share * PI), 0.210 - 0.300 * share), Vector2(0.185 - 0.030 * share, 0.120), 0.040, Vector3(74.0, 0.0, 0.0))
	s.paint(Surface.STONE, LAPIS, 0.3)
	s.egg(Vector3(0.0, 1.810, 0.090), Vector3(0.180, 0.165, 0.200))
	for band in 5:
		var is_gold := band % 2 == 0
		s.paint(Surface.METAL if is_gold else Surface.STONE, GOLD if is_gold else LAPIS, 0.3)
		s.block(Vector3(0.0, 1.790 - 0.085 * band, -0.095 - 0.012 * band), Vector3(0.250 - 0.030 * band, 0.080, 0.100), Vector3(8.0, 0.0, 0.0), 1.1, 0.014)
	for side in SIDES:
		for stripe in 5:
			var is_gold := stripe % 2 == 0
			s.paint(Surface.METAL if is_gold else Surface.STONE, GOLD if is_gold else LAPIS, 0.3)
			var place := Vector3((0.205 + 0.018 * stripe) * side, 1.765 - 0.082 * stripe, 0.170 + 0.012 * stripe)
			s.block(place, Vector3(0.085 + 0.016 * stripe, 0.076, 0.170), Vector3(-6.0, 12.0 * side, 9.0 * side), 0.94, 0.014)


func _add_wings(s: Sculpture) -> void:
	s.flap_from(1.45, 0.05)
	for side in SIDES:
		var root := Vector3(0.230 * side, 1.450, -0.250)
		for feather in 6:
			var share := feather / 5.0
			var is_broken := side > 0.0 and feather in [1, 2]
			var angle := lerpf(1.22, -0.10, share)
			var tall := lerpf(1.02, 0.58, share) * (0.48 if is_broken else 1.0)
			var way := Vector3(cos(angle) * side, sin(angle), -0.24)
			_paint_slab(s, [shade, rock, pale][feather % 3])
			s.blade(root, root + way * tall, 0.290, 0.085, Vector3(0.0, 0.0, 1.0), 0.32)
		s.paint(Surface.METAL, GOLD)
		s.path([root, root + Vector3(0.150 * side, 0.300, -0.05), root + Vector3(0.300 * side, 0.450, -0.09)], [0.080, 0.070, 0.030])
	s.stop_moving()


func add_forearm(s: Sculpture, side: float) -> void:
	var fist := Vector3(0.570 * arm_reach * side, 0.64, 0.12)
	s.paint(Surface.METAL, GOLD)
	s.hoop(Vector3(0.565 * arm_reach * side, 0.950, 0.035), Vector2(0.140, 0.145), 0.036, Vector3(-14.0, 0.0, 0.0))
	s.paint(Surface.BONE, CLAW)
	for claw in 3:
		var root := fist + Vector3(0.086 * (claw - 1), -0.130, 0.130)
		s.path([root, root + Vector3(0.0, -0.040, 0.070), root + Vector3(0.0, -0.130, 0.080)], [0.034, 0.028, 0.005])


func get_look() -> Dictionary:
	return {"brightness": 1.8, "rim_strength": 1.1, "rim_color": Color(0.86, 0.66, 0.46), "eye_glow": 1.8}
