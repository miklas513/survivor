extends "res://tools/sculpt/parts/wraith.gd"

const IRON := Color(0.30, 0.29, 0.35)
const EDGE := Color(0.62, 0.60, 0.68)
const RIFT := Color(0.60, 0.16, 0.95)
const CROWN_SPIKES := 9
const BLADES := 4
const BLADE_HEIGHT := 1.35


func _init() -> void:
	cloth = Color(0.14, 0.13, 0.17)
	shroud = Color(0.22, 0.06, 0.12)
	bone = Color(0.66, 0.60, 0.56)
	hollow = Color(0.02, 0.01, 0.03)
	glow = RIFT
	size = 2.0
	triangles = 3300


func build(s: Sculpture) -> void:
	super(s)
	s.cell = 0.021
	s.texture_size = 512
	_add_crown(s)
	for side in SIDES:
		_add_pauldron(s, side)
		_add_blades(s, side)


func add_face(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(Surface.METAL, IRON)
	s.melt(0.02)
	s.egg(Vector3(0.0, 1.625, 0.070), Vector3(0.088, 0.100, 0.082))
	s.limb(Vector3(0.0, 1.600, 0.115), Vector3(0.0, 1.470, 0.150), 0.062, 0.016)
	s.limb(Vector3(0.0, 1.690, 0.130), Vector3(0.0, 1.560, 0.172), 0.016, 0.014)
	s.melt(0.004)
	s.paint(Surface.VOID, hollow)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.042 * side, 1.632, 0.150), Vector3(0.034, 0.014, 0.036), Vector3(0.0, 0.0, 24.0 * side))
			for slit in 2:
				s.egg(Vector3((0.018 + 0.020 * slit) * side, 1.535, 0.160), Vector3(0.005, 0.034, 0.036))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.042 * side, 1.632, 0.128), Vector3(0.022, 0.008, 0.010), Vector3(0.0, 0.0, 24.0 * side))
	s.refine(1.0)


func _add_crown(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	var middle := Vector3(0.0, 1.715, 0.015)
	s.hoop(middle, Vector2(0.172, 0.178), 0.026, Vector3(-8.0, 0.0, 0.0))
	for spike in CROWN_SPIKES:
		var angle := TAU * spike / CROWN_SPIKES
		var way := Vector3(sin(angle) * 0.172, 0.022 * cos(angle), cos(angle) * 0.178)
		var tall := 0.36 if spike % 3 == 0 else 0.23
		s.blade(middle + way, middle + way * 1.32 + Vector3.UP * tall, 0.062, 0.034, Vector3(way.x, 0.0, way.z), 0.85)
	s.paint(Surface.GLOW, RIFT)
	s.egg(middle + Vector3(0.0, 0.02, 0.198), Vector3(0.024, 0.038, 0.014))


func _add_pauldron(s: Sculpture, side: float) -> void:
	var place := Vector3(0.275 * side, 1.42, 0.0)
	s.paint(Surface.METAL, IRON)
	s.melt(0.008)
	for plate in 3:
		var drop := Vector3(0.045 * side, -0.065, 0.0) * plate
		s.egg(place + drop, Vector3(0.150 - 0.018 * plate, 0.080, 0.155 - 0.012 * plate), Vector3(0.0, 0.0, -20.0 * side - 9.0 * side * plate))
	s.melt(0.0)
	s.paint(Surface.METAL, EDGE)
	for spike in 3:
		var root := place + Vector3(0.05 * side, 0.05, 0.085 * (spike - 1))
		s.limb(root, root + Vector3(0.13 * side, 0.24 - 0.05 * absf(spike - 1.0), 0.05 * (spike - 1)), 0.034, 0.004)


func _add_blades(s: Sculpture, side: float) -> void:
	s.flap_from(BLADE_HEIGHT, 0.10)
	s.strike_with_wing(side)
	for index in BLADES:
		var angle := deg_to_rad(28.0 + 25.0 * index)
		var way := Vector3(sin(angle) * side, cos(angle), 0.0)
		var root := Vector3(0.0, BLADE_HEIGHT, -0.34) + way * 0.42
		var tip := root + way * (0.66 - 0.07 * index) + Vector3(0.0, 0.0, -0.05)
		s.paint(Surface.METAL, IRON)
		s.blade(root, tip, 0.105, 0.036, Vector3.BACK, 0.55)
		s.paint(Surface.GLOW, RIFT)
		s.limb(root + way * 0.05 + Vector3(0.0, 0.0, 0.014), root.lerp(tip, 0.72) + Vector3(0.0, 0.0, 0.014), 0.011, 0.003)
	s.stop_moving()


func get_look() -> Dictionary:
	return {
		"brightness": 1.7, "rim_strength": 1.0, "rim_color": Color(0.62, 0.58, 0.74), "eye_glow": 1.1,
		"fade_top": 1.75, "fade_bottom": 0.15, "strands": 8.0, "veil_color": Color(0.36, 0.26, 0.44), "veil_strength": 0.28,
	}


func get_strikes() -> Dictionary:
	return {
		"size": size,
		"bends_between": Vector2(0.80, 1.20),
		"joints": {"arms": Vector3(0.20, 1.38, 0.0), "forearms": Vector3(0.315, 1.16, 0.12), "wings": Vector3(0.10, BLADE_HEIGHT, -0.30)},
		"blow": {
			"wind_up": {"arms": Vector3(-105.0, 0.0, 25.0), "forearms": Vector3(-20.0, 0.0, 0.0), "wings": Vector3(-28.0, 0.0, 26.0), "body": Vector4(-14.0, 0.0, 0.10, -0.06)},
			"strike": {"arms": Vector3(-15.0, 0.0, -6.0), "forearms": Vector3(28.0, 0.0, 0.0), "wings": Vector3(38.0, -22.0, -22.0), "body": Vector4(22.0, 0.0, -0.10, 0.12)},
		},
		"charge": {
			"wind_up": {"arms": Vector3(50.0, 0.0, 30.0), "wings": Vector3(0.0, 40.0, 10.0), "body": Vector4(-22.0, 0.0, 0.04, -0.16)},
			"strike": {"arms": Vector3(-35.0, 0.0, 0.0), "wings": Vector3(30.0, -22.0, 0.0), "body": Vector4(27.0, 0.0, -0.06, 0.20)},
		},
		"cast": {
			"wind_up": {"arms": Vector3(-25.0, 0.0, 82.0), "forearms": Vector3(-8.0, 0.0, 0.0), "wings": Vector3(-14.0, 14.0, 12.0), "body": Vector4(-12.0, 0.0, 0.14, 0.0)},
			"strike": {"arms": Vector3(-55.0, 0.0, 0.0), "forearms": Vector3(35.0, 0.0, 0.0), "wings": Vector3(20.0, -20.0, -8.0), "body": Vector4(16.0, 0.0, -0.06, 0.08)},
		},
	}
