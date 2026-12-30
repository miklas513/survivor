extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const WOOD := Color(0.40, 0.25, 0.14)
const DARK_WOOD := Color(0.24, 0.15, 0.09)
const IRON := Color(0.36, 0.33, 0.31)
const BRONZE := Color(0.76, 0.54, 0.22)
const GOLD := Color(1.0, 0.70, 0.14)
const DEEP_GOLD := Color(0.30, 0.17, 0.03)
const BONE := Color(0.82, 0.74, 0.56)
const RUBY := Color(0.55, 0.05, 0.05)
const HOLLOW := Color(0.02, 0.013, 0.010)
const HALF_LENGTH := 0.80
const HALF_DEPTH := 0.50
const RIM := 0.80
const PLANKS := 3
const COINS := 30


func build(s: Sculpture) -> void:
	s.cell = 0.017
	s.triangles = 1500
	s.texture_size = 512
	_add_box(s)
	_add_iron(s)
	_add_lock(s)
	_add_treasure(s)


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.6, "rim_strength": 0.9, "rim_color": Color(1.0, 0.84, 0.56), "eye_glow": 1.3}


func _add_box(s: Sculpture) -> void:
	s.paint(Surface.LEATHER, DARK_WOOD)
	s.block(Vector3(0.0, 0.40, 0.0), Vector3(1.50, 0.72, 0.92))
	for plank in PLANKS:
		var height := 0.17 + 0.235 * plank
		s.paint(Surface.LEATHER, WOOD.darkened(0.12 * ((plank + 1) % 3)))
		for side in SIDES:
			s.block(Vector3(0.0, height, HALF_DEPTH * 0.94 * side), Vector3(1.56, 0.215, 0.07), Vector3(0.0, 0.5 * plank * side, 0.4 * (plank - 1)))
			s.block(Vector3(HALF_LENGTH * 0.96 * side, height, 0.0), Vector3(0.07, 0.215, 0.92))
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void: s.block(Vector3(0.0, 0.92, 0.0), Vector3(1.40, 0.70, 0.80)))


func _add_iron(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	for side in SIDES:
		for depth in SIDES:
			s.block(Vector3(HALF_LENGTH * side, 0.42, HALF_DEPTH * depth), Vector3(0.12, 0.78, 0.12))
			s.egg(Vector3(0.80 * side, 0.05, 0.50 * depth), Vector3(0.115, 0.080, 0.115))
			s.block(Vector3(0.42 * side, 0.42, 0.515 * depth), Vector3(0.15, 0.78, 0.055))
			for nail in 3:
				s.egg(Vector3(0.42 * side, 0.16 + 0.25 * nail, 0.550 * depth), Vector3(0.036, 0.036, 0.026))
		s.block(Vector3(0.0, 0.755, HALF_DEPTH * side), Vector3(1.66, 0.085, 0.09))
		s.block(Vector3(HALF_LENGTH * side, 0.755, 0.0), Vector3(0.09, 0.085, 1.00))
		s.block(Vector3(0.0, 0.070, HALF_DEPTH * side), Vector3(1.66, 0.075, 0.09))
		s.hoop(Vector3(0.885 * side, 0.42, 0.0), Vector2(0.125, 0.125), 0.032, Vector3(0.0, 0.0, 90.0))


func _add_lock(s: Sculpture) -> void:
	s.paint(Surface.METAL, BRONZE)
	s.block(Vector3(0.0, 0.56, 0.535), Vector3(0.36, 0.40, 0.06), Vector3.ZERO, 0.85)
	s.refine(1.5)
	s.paint(Surface.BONE, BONE)
	s.melt(0.012)
	s.egg(Vector3(0.0, 0.62, 0.575), Vector3(0.120, 0.125, 0.075))
	s.egg(Vector3(0.0, 0.50, 0.585), Vector3(0.072, 0.070, 0.055))
	s.melt(0.0)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(Vector3(0.046 * side, 0.605, 0.645), Vector3(0.034, 0.034, 0.040))
		s.limb(Vector3(0.0, 0.52, 0.66), Vector3(0.0, 0.455, 0.66), 0.016, 0.024)
	)
	s.refine(1.0)


func _add_treasure(s: Sculpture) -> void:
	s.paint(Surface.BONE, DEEP_GOLD)
	s.melt(0.02)
	s.egg(Vector3(-0.10, 0.62, 0.0), Vector3(0.62, 0.20, 0.36))
	s.egg(Vector3(0.32, 0.64, 0.04), Vector3(0.34, 0.20, 0.30))
	s.melt(0.0)
	for coin in COINS:
		var angle := coin * 2.4
		var away := 0.06 + 0.52 * sqrt(coin / float(COINS))
		var place := Vector3(cos(angle) * away * 1.08, 0.825 - away * 0.13, sin(angle) * away * 0.58)
		s.paint(Surface.BONE, GOLD.darkened(0.14 * (coin % 4)), 0.3)
		s.egg(place, Vector3(0.066, 0.018, 0.066), Vector3(34.0 * sin(coin * 2.0), 0.0, 34.0 * cos(coin * 3.0)))
	s.paint(Surface.GLOW, GOLD)
	for spark in 5:
		s.egg(Vector3(-0.44 + 0.22 * spark, 0.79 + 0.01 * (spark % 2), 0.12 * sin(spark * 2.0)), Vector3(0.026, 0.014, 0.026))
	s.paint(Surface.CRYSTAL, RUBY)
	s.egg(Vector3(0.24, 0.845, 0.10), Vector3(0.050, 0.044, 0.050))
	s.paint(Surface.METAL, BRONZE)
	s.path([Vector3(-0.36, 0.72, 0.06), Vector3(-0.42, 0.86, 0.10)], [0.028, 0.026])
	s.limb(Vector3(-0.42, 0.86, 0.10), Vector3(-0.46, 0.95, 0.12), 0.050, 0.082)
