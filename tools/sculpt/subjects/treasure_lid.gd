extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const WOOD := Color(0.44, 0.28, 0.16)
const IRON := Color(0.38, 0.35, 0.33)
const BRONZE := Color(0.76, 0.54, 0.22)
const HOLLOW := Color(0.05, 0.032, 0.022)
const MIDDLE := Vector3(0.0, 0.0, 0.5)
const HALF_LENGTH := 0.80
const PLANKS := 7
const RISE := 0.42
const REACH := 0.49
const BANDS: Array[float] = [-0.78, -0.42, 0.42, 0.78]


func build(s: Sculpture) -> void:
	s.cell = 0.017
	s.triangles = 800
	s.texture_size = 512
	_add_planks(s)
	_add_bands(s)
	s.paint(Surface.METAL, BRONZE)
	s.block(MIDDLE + Vector3(0.0, 0.02, REACH + 0.045), Vector3(0.22, 0.20, 0.055))


func get_shader() -> String:
	return "scenery_sculpted"


func get_look() -> Dictionary:
	return {"brightness": 1.6, "rim_strength": 0.9, "rim_color": Color(1.0, 0.84, 0.56), "eye_glow": 1.3}


func _get_arch(share: float, wide: float) -> Vector3:
	var angle := PI * share
	return MIDDLE + Vector3(0.0, sin(angle) * RISE, cos(angle) * REACH) * wide


func _add_planks(s: Sculpture) -> void:
	for plank in PLANKS:
		var share := (plank + 0.5) / PLANKS
		var place := _get_arch(share, 0.95)
		var out := Vector3(0.0, sin(PI * share) / RISE, cos(PI * share) / REACH).normalized()
		s.paint(Surface.LEATHER, WOOD.darkened(0.13 * ((plank * 2) % 3)))
		s.block(place, Vector3(HALF_LENGTH * 2.0 - 0.04, 0.070, 0.205), Vector3(rad_to_deg(atan2(out.z, out.y)), 0.0, 0.4 * (plank % 3 - 1)))
	for side in SIDES:
		s.paint(Surface.LEATHER, WOOD.darkened(0.25))
		s.egg(MIDDLE + Vector3.RIGHT * 0.75 * side, Vector3(0.060, RISE * 0.94, REACH * 0.94))
	s.paint(Surface.LEATHER, HOLLOW)
	s.carve(func() -> void:
		s.block(MIDDLE + Vector3(0.0, -0.40, 0.0), Vector3(2.0, 0.80, 1.4))
		s.block(MIDDLE + Vector3(0.0, 0.10, 0.0), Vector3(1.38, 0.24, 0.72))
	)


func _add_bands(s: Sculpture) -> void:
	for band in BANDS:
		s.paint(Surface.METAL, IRON)
		for step in 8:
			var from := _get_arch(step / 8.0, 1.0)
			var to := _get_arch((step + 1) / 8.0, 1.0)
			var out := ((from + to) * 0.5 - MIDDLE).normalized()
			s.block((from + to) * 0.5 + Vector3.RIGHT * band, Vector3(0.15, 0.060, from.distance_to(to) + 0.03), Vector3(rad_to_deg(atan2(out.z, out.y)), 0.0, 0.0))
		for stud: float in [0.22, 0.50, 0.78]:
			var place := _get_arch(stud, 1.05) + Vector3.RIGHT * band
			var way := (place - MIDDLE - Vector3.RIGHT * band).normalized()
			s.limb(place - way * 0.02, place + way * 0.115, 0.044, 0.006)
	s.paint(Surface.METAL, IRON)
	for side in SIDES:
		s.block(MIDDLE + Vector3(0.0, 0.035, REACH * side), Vector3(1.66, 0.075, 0.075))
