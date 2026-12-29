extends "res://tools/sculpt/subjects/skeleton.gd"

const GOLD := Color(0.74, 0.53, 0.20)
const CAPE := Color(0.42, 0.06, 0.05)
const BLADE := Color(0.66, 0.68, 0.72)
const CROWN_SPIKES := 7
const HAND := Vector3(0.275, 0.925, 0.21)
const SHIELD := Vector3(-0.33, 0.98, 0.26)


func _init() -> void:
	size = 1.32
	triangles = 2000
	bone = Color(0.80, 0.70, 0.50)
	rag = CAPE
	rust = GOLD
	eye = Color(1.0, 0.62, 0.14)


func _add_equipment(s: Sculpture) -> void:
	s.cell = 0.0165
	s.texture_size = 512
	_add_crown(s)
	_add_mantle(s)
	_add_shield(s)
	_add_greatsword(s)


func _add_crown(s: Sculpture) -> void:
	s.paint(Surface.METAL, GOLD)
	s.hoop(Vector3(0.0, 1.665, 0.045), Vector2(0.132, 0.146), 0.021, Vector3(-6.0, 0.0, 0.0))
	for spike in CROWN_SPIKES:
		var angle := TAU * spike / CROWN_SPIKES
		var way := Vector3(sin(angle) * 0.132, 0.0, cos(angle) * 0.146)
		var root := Vector3(0.0, 1.665, 0.045) + way
		var tall := 0.13 if spike % 2 == 0 else 0.19
		s.blade(root, root + way * 0.22 + Vector3.UP * tall, 0.062, 0.034, way, 0.9)


func _add_mantle(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.3)
	s.paint(Surface.CLOTH, CAPE, 1.7)
	s.skirt(Vector3(0.0, 0.26, -0.27), Vector3(0.0, 1.36, -0.09), 0.34, 0.20, 0.34, Vector2(8.0, 0.05))
	s.stop_moving()
	s.paint(Surface.METAL, GOLD)
	s.melt(0.01)
	for side in SIDES:
		var place := Vector3(0.235 * side, 1.345, 0.0)
		s.egg(place, Vector3(0.125, 0.082, 0.125), Vector3(0.0, 0.0, -24.0 * side))
		s.egg(place + Vector3(0.035 * side, -0.055, 0.0), Vector3(0.110, 0.066, 0.115), Vector3(0.0, 0.0, -34.0 * side))
		s.limb(place + Vector3(0.04 * side, 0.05, 0.0), place + Vector3(0.12 * side, 0.20, 0.0), 0.030, 0.006)
	s.melt(0.0)
	s.hoop(Vector3(0.0, 0.885, 0.0), Vector2(0.142, 0.115), 0.026)


func _add_shield(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, arm_swing * 0.4)
	s.paint(Surface.METAL, GOLD)
	s.egg(SHIELD, Vector3(0.235, 0.285, 0.045), Vector3(0.0, -18.0, 0.0))
	s.paint(Surface.LEATHER, CAPE)
	s.egg(SHIELD + Vector3(-0.004, 0.0, 0.014), Vector3(0.200, 0.250, 0.044), Vector3(0.0, -18.0, 0.0))
	s.paint(Surface.METAL, GOLD)
	s.egg(SHIELD + Vector3(-0.014, 0.0, 0.050), Vector3(0.060, 0.060, 0.034))
	for turn in 4:
		var way := Vector3(sin(turn * PI * 0.5) * 0.18, cos(turn * PI * 0.5) * 0.23, 0.0)
		s.limb(SHIELD + Vector3(-0.012, 0.0, 0.046), SHIELD + way + Vector3(0.004 + way.x * 0.3, 0.0, 0.022), 0.022, 0.012)
	s.stop_moving()


func _add_greatsword(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing)
	var way := Vector3(0.16, 0.80, 0.50).normalized()
	s.paint(Surface.LEATHER, grip)
	s.limb(HAND - way * 0.16, HAND + way * 0.10, 0.021, 0.021)
	s.paint(Surface.METAL, GOLD)
	s.egg(HAND - way * 0.18, Vector3.ONE * 0.034)
	s.limb(HAND + way * 0.11 - Vector3(0.15, 0.0, 0.0), HAND + way * 0.11 + Vector3(0.15, 0.0, 0.0), 0.022, 0.022)
	s.paint(Surface.METAL, BLADE)
	s.blade(HAND + way * 0.10, HAND + way * 1.02, 0.135, 0.040, Vector3(0.0, -0.5, 0.8), 0.3)
	s.stop_moving()
