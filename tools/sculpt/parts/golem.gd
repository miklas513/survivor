extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const HOLLOW := Color(0.02, 0.016, 0.014)
const RUST := Color(0.34, 0.24, 0.18)
const HIP_HEIGHT := 0.62
const SHOULDER_HEIGHT := 1.42
const LEG_SWING := 0.5
const ARM_SWING := 0.45

var rock := Color(0.60, 0.54, 0.44)
var shade := Color(0.38, 0.33, 0.28)
var crystal := Color(0.10, 0.55, 0.70)
var glow := Color(1.0, 0.55, 0.14)
var size := 0.95
var crystal_length := 0.0
var arm_reach := 1.0
var triangles := 1450


func build(s: Sculpture) -> void:
	s.cell = 0.0145 * size
	s.triangles = triangles
	s.scale_everything(size)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_torso(s)
	add_chest(s)
	add_head(s)
	if crystal_length > 0.0:
		add_back(s)
	for side in SIDES:
		_add_arm(s, side)


func add_chest(s: Sculpture) -> void:
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		s.path([Vector3(-0.09, 1.38, 0.36), Vector3(0.02, 1.24, 0.40), Vector3(-0.05, 1.12, 0.40), Vector3(0.07, 0.98, 0.36)], [0.022, 0.050, 0.042, 0.016])
	)
	s.melt(0.0)
	s.paint(Surface.FLAME, glow)
	s.path([Vector3(-0.08, 1.35, 0.30), Vector3(0.02, 1.24, 0.335), Vector3(-0.05, 1.12, 0.335), Vector3(0.06, 1.00, 0.30)], [0.020, 0.044, 0.036, 0.014])


func add_head(s: Sculpture) -> void:
	s.refine(1.35)
	s.paint(Surface.STONE, rock, 0.35)
	s.melt(0.014)
	s.block(Vector3(0.0, 1.60, 0.27), Vector3(0.30, 0.26, 0.30), Vector3(4.0, 7.0, 0.0), 0.82, 0.03)
	s.block(Vector3(0.0, 1.50, 0.33), Vector3(0.24, 0.13, 0.24), Vector3(8.0, -5.0, 0.0), 1.05, 0.02)
	s.paint(Surface.STONE, shade, 0.35)
	s.block(Vector3(0.0, 1.665, 0.36), Vector3(0.33, 0.075, 0.17), Vector3(14.0, 4.0, 3.0), 0.9, 0.02)
	s.melt(0.004)
	s.paint(Surface.VOID, HOLLOW)
	s.carve(func() -> void:
		for side in SIDES:
			s.block(Vector3(0.075 * side, 1.600, 0.425), Vector3(0.080, 0.045, 0.10), Vector3(0.0, 0.0, 12.0 * side))
		s.block(Vector3(0.0, 1.510, 0.445), Vector3(0.17, 0.018, 0.08))
	)
	s.melt(0.0)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.075 * side, 1.600, 0.385), Vector3(0.022, 0.013, 0.016))
	s.refine(1.0)


func add_back(s: Sculpture) -> void:
	for shard: Array in [
		[Vector3(0.0, 1.45, -0.20), Vector3(0.02, 0.92, -0.42), 0.20],
		[Vector3(-0.24, 1.46, -0.12), Vector3(-0.34, 0.74, -0.26), 0.16],
		[Vector3(0.26, 1.44, -0.12), Vector3(0.40, 0.66, -0.22), 0.16],
		[Vector3(-0.10, 1.25, -0.26), Vector3(-0.18, 0.40, -0.54), 0.13],
		[Vector3(0.14, 1.22, -0.26), Vector3(0.22, 0.42, -0.50), 0.13],
	]:
		add_crystal(s, shard[0], shard[1] * crystal_length, shard[2])


func add_crystal(s: Sculpture, root: Vector3, way: Vector3, width: float) -> void:
	s.paint(Surface.CRYSTAL, crystal)
	s.blade(root, root + way, width, width * 0.75, Vector3(way.z, 0.2, -way.x).normalized(), 0.45)


func add_forearm(_s: Sculpture, _side: float) -> void:
	pass


func add_rock(s: Sculpture, center: Vector3, size: Vector3, turn: Vector3, taper := 0.8) -> void:
	s.melt(0.05)
	s.block(center, size, turn, taper, 0.09)
	s.block(center, size * Vector3(0.86, 0.90, 0.92), turn + Vector3(24.0, 38.0, 21.0), 0.85, 0.08)
	s.melt(0.0)


func add_chips(s: Sculpture, chips: Array[Vector3], width: float) -> void:
	for index in chips.size():
		s.block(chips[index], Vector3(width, width * 0.8, width * 0.9), Vector3(index * 53.0, index * 71.0, index * 37.0), 0.65, 0.02)


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.paint(Surface.STONE, shade, 0.35)
	s.melt(0.010)
	s.block(Vector3(0.21 * side, 0.52, 0.0), Vector3(0.25, 0.30, 0.28), Vector3(0.0, 14.0 * side, 6.0 * side), 0.9, 0.03)
	s.paint(Surface.STONE, rock, 0.35)
	add_rock(s, Vector3(0.235 * side, 0.27, 0.015), Vector3(0.31, 0.32, 0.33), Vector3(3.0, -10.0 * side, -4.0 * side), 0.78)
	s.paint(Surface.STONE, shade, 0.35)
	s.block(Vector3(0.245 * side, 0.075, 0.075), Vector3(0.33, 0.14, 0.44), Vector3(0.0, 9.0 * side, 0.0), 0.82, 0.03)
	for toe in 3:
		s.egg(Vector3((0.245 + 0.095 * (toe - 1)) * side, 0.050, 0.285), Vector3(0.052, 0.050, 0.060))
	s.melt(0.0)
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.melt(0.012)
	s.paint(Surface.STONE, shade, 0.35)
	s.block(Vector3(0.0, 0.75, 0.0), Vector3(0.50, 0.26, 0.36), Vector3(0.0, 8.0, 0.0), 0.9, 0.04)
	s.block(Vector3(0.02, 0.95, 0.03), Vector3(0.46, 0.24, 0.38), Vector3(0.0, -12.0, 3.0), 1.1, 0.04)
	s.paint(Surface.STONE, rock, 0.35)
	add_rock(s, Vector3(0.0, 1.22, 0.05), Vector3(0.66, 0.42, 0.54), Vector3(8.0, 5.0, 0.0), 1.12)
	add_rock(s, Vector3(-0.27, 1.46, -0.03), Vector3(0.42, 0.28, 0.44), Vector3(0.0, 24.0, 12.0), 0.75)
	add_rock(s, Vector3(0.28, 1.42, -0.03), Vector3(0.40, 0.26, 0.44), Vector3(0.0, -18.0, -10.0), 0.75)
	s.paint(Surface.STONE, shade, 0.35)
	s.block(Vector3(0.0, 1.50, -0.13), Vector3(0.36, 0.26, 0.30), Vector3(-10.0, 30.0, 0.0), 0.7, 0.05)
	s.block(Vector3(0.21, 1.10, 0.27), Vector3(0.20, 0.17, 0.12), Vector3(4.0, 20.0, 16.0), 0.8, 0.03)
	s.block(Vector3(-0.22, 1.27, 0.28), Vector3(0.21, 0.20, 0.12), Vector3(4.0, -16.0, -12.0), 0.8, 0.03)
	add_chips(s, [Vector3(-0.36, 1.62, 0.02), Vector3(0.40, 1.56, 0.08), Vector3(0.20, 1.36, 0.31), Vector3(-0.24, 1.04, 0.24), Vector3(-0.14, 1.60, -0.24), Vector3(0.24, 0.86, 0.18)], 0.12)
	s.melt(0.0)


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	var elbow := Vector3(0.555 * arm_reach * side, 1.08, 0.0)
	var fist := Vector3(0.570 * arm_reach * side, 0.64, 0.12)
	s.melt(0.010)
	s.paint(Surface.STONE, rock, 0.35)
	add_rock(s, Vector3(0.50 * side, 1.38, 0.0), Vector3(0.32, 0.30, 0.36), Vector3(6.0, 12.0 * side, -18.0 * side), 0.8)
	s.paint(Surface.STONE, shade, 0.35)
	s.block(elbow + Vector3(0.0, 0.06, 0.0), Vector3(0.19, 0.30, 0.21), Vector3(0.0, 20.0 * side, 6.0 * side), 0.9, 0.03)
	s.paint(Surface.STONE, rock, 0.35)
	add_rock(s, elbow.lerp(fist, 0.52), Vector3(0.29, 0.36, 0.30), Vector3(-14.0, -10.0 * side, 0.0), 0.76)
	s.paint(Surface.STONE, shade, 0.35)
	s.block(fist, Vector3(0.27, 0.19, 0.27), Vector3(-8.0, 6.0 * side, 0.0), 1.0, 0.04)
	add_chips(s, [elbow + Vector3(0.10 * side, -0.02, 0.05), fist + Vector3(0.09 * side, 0.13, 0.06)], 0.12)
	for finger in 3:
		s.block(fist + Vector3(0.082 * (finger - 1), -0.10, 0.085), Vector3(0.075, 0.15, 0.10), Vector3(14.0, 0.0, 0.0), 1.1, 0.02)
	s.melt(0.0)
	add_forearm(s, side)
	s.stop_moving()
