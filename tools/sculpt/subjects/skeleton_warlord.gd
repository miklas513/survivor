extends "res://tools/sculpt/subjects/skeleton.gd"

const IRON := Color(0.30, 0.29, 0.34)
const EDGE := Color(0.66, 0.66, 0.74)
const HORN := Color(0.74, 0.66, 0.48)
const CAPE := Color(0.22, 0.09, 0.30)
const RUNE := Color(0.72, 0.30, 1.0)
const HAND := Vector3(0.275, 0.925, 0.21)


func _init() -> void:
	size = 1.52
	triangles = 2300
	bone = Color(0.66, 0.59, 0.46)
	rag = CAPE
	rust = IRON
	eye = RUNE
	arm_swing = 0.32


func _add_equipment(s: Sculpture) -> void:
	s.cell = 0.0185
	s.texture_size = 512
	_add_helmet(s)
	_add_armor(s)
	_add_axe(s)


func _add_helmet(s: Sculpture) -> void:
	s.paint(Surface.METAL, IRON)
	s.melt(0.012)
	s.egg(Vector3(0.0, 1.665, 0.035), Vector3(0.150, 0.115, 0.165))
	s.limb(Vector3(0.0, 1.70, 0.185), Vector3(0.0, 1.55, 0.212), 0.022, 0.014)
	for side in SIDES:
		s.limb(Vector3(0.125 * side, 1.64, 0.06), Vector3(0.115 * side, 1.47, 0.10), 0.045, 0.022)
	s.melt(0.0)
	s.hoop(Vector3(0.0, 1.645, 0.035), Vector2(0.150, 0.166), 0.018)
	s.paint(Surface.BONE, HORN)
	s.melt(0.01)
	for side in SIDES:
		s.path(
			[Vector3(0.13 * side, 1.70, 0.02), Vector3(0.27 * side, 1.72, 0.0), Vector3(0.36 * side, 1.84, 0.03), Vector3(0.34 * side, 2.01, 0.10)],
			[0.056, 0.050, 0.034, 0.007]
		)
	s.melt(0.0)


func _add_armor(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.3)
	s.paint(Surface.CLOTH, CAPE, 1.8)
	s.skirt(Vector3(0.0, 0.22, -0.29), Vector3(0.0, 1.36, -0.10), 0.37, 0.21, 0.34, Vector2(8.0, 0.055))
	s.stop_moving()
	s.paint(Surface.METAL, IRON)
	s.melt(0.02)
	s.egg(Vector3(0.0, 1.19, 0.015), Vector3(0.185, 0.165, 0.145))
	s.limb(Vector3(0.0, 1.06, 0.13), Vector3(0.0, 1.30, 0.13), 0.028, 0.020)
	s.melt(0.0)
	s.hoop(Vector3(0.0, 0.90, 0.0), Vector2(0.150, 0.120), 0.032)
	s.paint(Surface.GLOW, RUNE)
	s.blade(Vector3(0.0, 1.14, 0.158), Vector3(0.0, 1.27, 0.156), 0.050, 0.030, Vector3.BACK, 0.9)
	for side in SIDES:
		var place := Vector3(0.255 * side, 1.35, 0.0)
		s.paint(Surface.METAL, IRON)
		s.egg(place, Vector3(0.150, 0.100, 0.145), Vector3(0.0, 0.0, -22.0 * side))
		s.egg(place + Vector3(0.04 * side, -0.07, 0.0), Vector3(0.125, 0.075, 0.130), Vector3(0.0, 0.0, -34.0 * side))
		s.paint(Surface.BONE, HORN)
		s.limb(place + Vector3(0.03 * side, 0.07, 0.03), place + Vector3(0.11 * side, 0.25, 0.04), 0.034, 0.006)
		s.limb(place + Vector3(0.09 * side, 0.03, -0.03), place + Vector3(0.23 * side, 0.14, -0.03), 0.030, 0.006)


func _add_axe(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -arm_swing)
	var way := Vector3(0.14, 0.86, 0.46).normalized()
	s.paint(Surface.BARK, grip, 0.4)
	s.limb(HAND - way * 0.45, HAND + way * 0.86, 0.024, 0.026)
	var head := HAND + way * 0.72
	s.paint(Surface.METAL, IRON)
	s.block(head, Vector3(0.10, 0.15, 0.08), Vector3(28.0, 0.0, -9.0))
	for side in SIDES:
		var out := Vector3(side, 0.0, 0.0)
		s.paint(Surface.METAL, IRON)
		s.limb(head, head + out * 0.19, 0.055, 0.160, 0.20, Vector3(0.0, -0.46, 0.86))
		s.paint(Surface.METAL, EDGE)
		s.path(
			[head + out * 0.16 + way * 0.24, head + out * 0.25 + way * 0.09, head + out * 0.25 - way * 0.09, head + out * 0.16 - way * 0.22],
			[0.008, 0.042, 0.042, 0.008], 0.45, Vector3(0.0, -0.46, 0.86)
		)
	s.stop_moving()
