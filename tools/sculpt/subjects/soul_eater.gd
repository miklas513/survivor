extends "res://tools/sculpt/parts/demon.gd"

const SOUL := Color(0.36, 1.0, 0.82)
const GUM := Color(0.40, 0.10, 0.14)
const CHAIN := Color(0.30, 0.28, 0.30)
const TEETH := 6
const SKULLS: Array[Vector3] = [Vector3(-0.17, 0.72, 0.20), Vector3(0.18, 0.70, 0.19), Vector3(0.02, 0.62, 0.24)]


func _init() -> void:
	skin = Color(0.33, 0.32, 0.31)
	limbs = Color(0.22, 0.20, 0.22)
	claws = Color(0.16, 0.13, 0.14)
	horn = Color(0.24, 0.21, 0.21)
	fangs = Color(0.80, 0.72, 0.54)
	glow = SOUL
	relief = 0.4
	stoop = 16.0
	size = 2.0
	bulk = 1.42
	triangles = 2400
	leg_swing = 0.42
	arm_swing = 0.34


func build(s: Sculpture) -> void:
	super(s)
	s.texture_size = 512


func add_chest(s: Sculpture) -> void:
	s.refine(1.3)
	s.melt(0.012)
	s.paint(Surface.SKIN, GUM, 0.4)
	s.egg(Vector3(0.0, 1.07, 0.165), Vector3(0.120, 0.225, 0.100))
	s.carve(func() -> void:
		s.egg(Vector3(0.0, 1.07, 0.255), Vector3(0.078, 0.185, 0.115))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, SOUL)
	s.egg(Vector3(0.0, 1.06, 0.175), Vector3(0.034, 0.110, 0.026))
	s.paint(Surface.BONE, fangs)
	for tooth in TEETH:
		var height := 0.92 + 0.060 * tooth
		var wide := 0.098 * sqrt(1.0 - pow((height - 1.07) / 0.21, 2.0))
		for side in SIDES:
			s.limb(Vector3(wide * side, height, 0.245), Vector3((wide - 0.066) * side, height + 0.012 * side, 0.268), 0.019, 0.003)
	s.refine(1.0)
	s.paint(Surface.BONE, horn)
	for side in SIDES:
		for spike in 4:
			var root := Vector3((0.13 + 0.07 * spike) * side, 1.41 - 0.035 * spike, -0.12)
			s.limb(root, root + Vector3(0.05 * side, 0.27 - 0.04 * spike, -0.12), 0.036, 0.004)


func add_clothes(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.32)
	s.paint(Surface.CLOTH, CHAIN, 1.9)
	s.skirt(Vector3(0.0, 0.36, 0.0), Vector3(0.0, 0.82, 0.0), 0.310, 0.230, 0.85, Vector2(8.0, 0.05))
	s.stop_moving()
	s.paint(Surface.METAL, CHAIN)
	s.hoop(Vector3(0.0, 0.83, 0.0), Vector2(0.235, 0.195), 0.028)
	for skull in SKULLS:
		_add_skull(s, skull)


func _add_skull(s: Sculpture, place: Vector3) -> void:
	s.paint(Surface.BONE, fangs)
	s.melt(0.01)
	s.egg(place, Vector3(0.052, 0.054, 0.054))
	s.egg(place + Vector3(0.0, -0.045, 0.018), Vector3(0.034, 0.034, 0.034))
	s.melt(0.003)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.egg(place + Vector3(0.021 * side, -0.005, 0.050), Vector3(0.015, 0.016, 0.020))
	)
	s.melt(0.0)


func get_look() -> Dictionary:
	return {"brightness": 1.55, "rim_strength": 1.0, "rim_color": Color(0.50, 0.80, 0.76), "eye_glow": 1.6}
