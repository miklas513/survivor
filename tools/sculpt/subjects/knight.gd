extends "res://tools/sculpt/parts/clean_hero.gd"

const STEEL := Color("8d9dbe")
const DARK_STEEL := Color("4a5474")
const BLADE := Color("c9d6ee")
const CLOTH := Color("c4242f")
const BROW := Color("7a4526")
const HELM := Vector3(0.0, 1.11, 0.02)
const HELM_RADII := Vector3(0.335, 0.315, 0.325)
const FACE := Vector2(0.0, 1.025)
const FACE_RADIUS := 0.225
const RIM_STEPS := 22
const CREST_STEPS := 8
const SWORD_SHARE := 0.6
const SHIELD_SHARE := 0.4


func build(s: Sculpture) -> void:
	start(s)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_tunic(s)
	_add_cape(s)
	_add_helm(s)
	_add_plume(s)
	_add_arm(s, 1.0, SWORD_SHARE)
	_add_sword(s)
	_add_arm(s, -1.0, SHIELD_SHARE)
	_add_shield(s)


func _get_elbow(side: float) -> Vector3:
	return Vector3(0.43 * side, 0.63, 0.06)


func _get_hand(side: float) -> Vector3:
	return Vector3(0.47 * side, 0.54, 0.27)


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.paint(Surface.VOID, DARK_STEEL)
	s.limb(Vector3(0.13 * side, 0.42, 0.0), Vector3(0.15 * side, 0.20, 0.0), 0.105, 0.100)
	s.paint(Surface.VOID, STEEL)
	s.limb(Vector3(0.155 * side, 0.115, 0.0), Vector3(0.175 * side, 0.105, 0.17), 0.110, 0.108)
	s.paint(Surface.VOID, GOLD)
	s.hoop(Vector3(0.15 * side, 0.225, 0.0), Vector2(0.105, 0.105), 0.028)
	s.stop_moving()


func _add_tunic(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, LEG_SWING * 0.5)
	s.paint(Surface.VOID, CLOTH)
	s.skirt(Vector3(0.0, 0.29, 0.0), Vector3(0.0, 0.74, 0.0), 0.345, 0.25, 1.0, Vector2.ZERO)
	s.paint(Surface.VOID, GOLD)
	s.hoop(Vector3(0.0, 0.30, 0.0), Vector2(0.343, 0.343), 0.034)
	s.stop_moving()
	s.paint(Surface.VOID, STEEL)
	s.egg(Vector3(0.0, 0.70, 0.0), Vector3(0.285, 0.215, 0.262))
	s.paint(Surface.VOID, LEATHER)
	s.hoop(Vector3(0.0, 0.51, 0.0), Vector2(0.285, 0.285), 0.043)
	s.paint(Surface.VOID, GOLD)
	s.block(Vector3(0.0, 0.51, 0.330), Vector3(0.14, 0.115, 0.05))
	s.paint(Surface.VOID, DARK)
	s.block(Vector3(0.0, 0.51, 0.350), Vector3(0.07, 0.05, 0.03))


func _add_cape(s: Sculpture) -> void:
	s.drape_from(HIP_HEIGHT, 0.2)
	s.paint(Surface.VOID, CLOTH)
	s.skirt(Vector3(0.0, 0.17, -0.20), Vector3(0.0, 0.86, -0.10), 0.385, 0.235, 0.62, Vector2(7.0, 0.022))
	s.stop_moving()


func _add_helm(s: Sculpture) -> void:
	s.refine(1.4)
	s.paint(Surface.VOID, STEEL)
	s.egg(HELM, HELM_RADII)
	s.carve(func() -> void:
		s.limb(Vector3(FACE.x, FACE.y, 0.20), Vector3(FACE.x, FACE.y, 0.60), FACE_RADIUS, FACE_RADIUS)
	)
	add_head(s, SKIN, BROW)
	add_smile(s)
	s.paint(Surface.VOID, GOLD)
	var rim: Array[Vector3] = []
	var widths: Array[float] = []
	for step in RIM_STEPS + 1:
		var way := Vector2.from_angle(TAU * step / RIM_STEPS)
		rim.append(_get_helm_point(FACE + way * (FACE_RADIUS + 0.008)))
		widths.append(0.027)
	s.path(rim, widths)
	var crest: Array[Vector3] = []
	var heights: Array[float] = []
	for step in CREST_STEPS + 1:
		var angle := lerpf(0.72, PI - 0.25, step / float(CREST_STEPS))
		crest.append(HELM + Vector3(0.0, sin(angle) * HELM_RADII.y, cos(angle) * HELM_RADII.z))
		heights.append(0.030)
	s.path(crest, heights)
	s.refine(1.0)


func _get_helm_point(spot: Vector2) -> Vector3:
	var share := Vector2((spot.x - HELM.x) / HELM_RADII.x, (spot.y - HELM.y) / HELM_RADII.y)
	var depth := sqrt(maxf(1.0 - share.length_squared(), 0.0))
	return Vector3(spot.x, spot.y, HELM.z + HELM_RADII.z * depth)


func _add_plume(s: Sculpture) -> void:
	s.paint(Surface.VOID, CLOTH)
	s.melt(0.03)
	s.path(
		[Vector3(0.0, 1.42, 0.03), Vector3(0.0, 1.57, -0.01), Vector3(0.0, 1.62, -0.15), Vector3(0.0, 1.54, -0.30), Vector3(0.0, 1.38, -0.40), Vector3(0.0, 1.20, -0.45)],
		[0.045, 0.080, 0.098, 0.098, 0.078, 0.022]
	)
	s.melt(0.0)


func _add_arm(s: Sculpture, side: float, share: float) -> void:
	var elbow := _get_elbow(side)
	var hand := _get_hand(side)
	var along := (hand - elbow).normalized()
	var turn := Basis(Quaternion(Vector3.UP, along)).get_euler() * 180.0 / PI
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side * share)
	s.paint(Surface.VOID, DARK_STEEL)
	s.limb(Vector3(0.27 * side, 0.75, 0.0), elbow, 0.090, 0.088)
	s.limb(elbow, hand, 0.088, 0.085)
	s.paint(Surface.VOID, GOLD)
	s.hoop(elbow.lerp(hand, 0.60), Vector2.ONE * 0.085, 0.032, turn)
	s.paint(Surface.VOID, STEEL)
	s.egg(hand, Vector3.ONE * 0.098)
	s.egg(Vector3(0.315 * side, 0.775, 0.0), Vector3(0.150, 0.125, 0.155), Vector3(0.0, 0.0, -22.0 * side))
	s.paint(Surface.VOID, GOLD)
	s.hoop(Vector3(0.335 * side, 0.725, 0.0), Vector2(0.138, 0.143), 0.026, Vector3(0.0, 0.0, 22.0 * side))
	s.stop_moving()


func _add_sword(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * SWORD_SHARE)
	var hand := _get_hand(1.0)
	var way := Vector3(0.22, 0.88, 0.34).normalized()
	var across := Vector3.RIGHT - way * way.x
	across = across.normalized()
	s.paint(Surface.VOID, LEATHER)
	s.limb(hand - way * 0.14, hand + way * 0.12, 0.034, 0.034)
	s.paint(Surface.VOID, GOLD)
	s.egg(hand - way * 0.165, Vector3.ONE * 0.052)
	s.limb(hand + way * 0.135 - across * 0.135, hand + way * 0.135 + across * 0.135, 0.036, 0.036)
	s.paint(Surface.VOID, BLADE)
	s.blade(hand + way * 0.13, hand + way * 0.80, 0.150, 0.070, across.cross(way), 0.30)
	s.stop_moving()


func _add_shield(s: Sculpture) -> void:
	s.swing_from(SHOULDER_HEIGHT, ARM_SWING * SHIELD_SHARE)
	s.place(Transform3D(Basis.from_euler(Vector3(-0.10, -0.45, 0.0)), Vector3(-0.49, 0.53, 0.36)))
	s.paint(Surface.VOID, CLOTH)
	s.egg(Vector3.ZERO, Vector3(0.245, 0.245, 0.060))
	s.paint(Surface.VOID, GOLD)
	s.hoop(Vector3.ZERO, Vector2(0.245, 0.245), 0.036, Vector3(90.0, 0.0, 0.0))
	s.block(Vector3(0.0, 0.0, 0.050), Vector3(0.066, 0.290, 0.040), Vector3.ZERO, 1.0, 0.016)
	s.block(Vector3(0.0, 0.0, 0.050), Vector3(0.290, 0.066, 0.040), Vector3.ZERO, 1.0, 0.016)
	s.reset_place()
	s.stop_moving()
