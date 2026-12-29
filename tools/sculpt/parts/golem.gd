extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Mineral := preload("res://tools/sculpt/parts/mineral.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const HOLLOW := Color(0.02, 0.016, 0.014)
const RUST := Color(0.34, 0.24, 0.18)
const HIP_HEIGHT := 0.62
const SHOULDER_HEIGHT := 1.42
const LEG_SWING := 0.5
const ARM_SWING := 0.45
const RUBBLE_SIZE := 0.095

var rock := Color(0.60, 0.54, 0.44)
var shade := Color(0.38, 0.33, 0.28)
var pale := Color(0.70, 0.64, 0.54)
var core := Color(0.09, 0.075, 0.065)
var crystal := Color(0.10, 0.55, 0.70)
var glow := Color(1.0, 0.55, 0.14)
var growth := 0.0
var size := 0.95
var crystal_length := 0.0
var arm_reach := 1.0
var triangles := 1450


func build(s: Sculpture) -> void:
	s.cell = 0.0135 * size
	s.triangles = triangles
	s.scale_everything(size)
	for side in SIDES:
		_add_leg(s, side)
	s.bob_with_steps()
	_add_torso(s)
	_add_shoulders(s)
	add_chest(s)
	add_head(s)
	if crystal_length > 0.0:
		add_back(s)
	for side in SIDES:
		_add_arm(s, side)


func add_chest(s: Sculpture) -> void:
	s.paint(Surface.FLAME, glow)
	s.path([Vector3(-0.07, 1.36, 0.22), Vector3(0.03, 1.24, 0.27), Vector3(-0.03, 1.10, 0.25), Vector3(0.05, 0.98, 0.20)], [0.016, 0.036, 0.030, 0.010])


func add_head(s: Sculpture) -> void:
	s.refine(1.3)
	s.paint(Surface.CRAG, core)
	s.block(Vector3(0.0, 1.55, 0.22), Vector3(0.24, 0.24, 0.28))
	_paint_slab(s, rock)
	s.boulder(Vector3(0.0, 1.70, 0.24), Vector3(0.31, 0.16, 0.32), Vector3(8.0, 9.0, -4.0), 0.86)
	_paint_slab(s, shade)
	s.boulder(Vector3(0.0, 1.672, 0.360), Vector3(0.32, 0.060, 0.13), Vector3(12.0, 4.0, 4.0))
	for side in SIDES:
		s.boulder(Vector3(0.125 * side, 1.535, 0.295), Vector3(0.09, 0.10, 0.20), Vector3(6.0, 14.0 * side, 8.0 * side))
	_paint_slab(s, pale)
	s.boulder(Vector3(0.010, 1.475, 0.345), Vector3(0.25, 0.095, 0.22), Vector3(12.0, -6.0, -3.0), 1.08)
	s.paint(Surface.GLOW, glow)
	for side in SIDES:
		s.egg(Vector3(0.068 * side, 1.600, 0.375), Vector3(0.030, 0.017, 0.022))
	s.refine(1.0)


func add_back(s: Sculpture) -> void:
	for shard: Array in [
		[Vector3(0.02, 1.48, -0.20), Vector3(0.06, 0.86, -0.36), 0.20, false],
		[Vector3(-0.25, 1.48, -0.12), Vector3(-0.36, 0.62, -0.20), 0.15, true],
		[Vector3(0.27, 1.45, -0.12), Vector3(0.44, 0.48, -0.26), 0.17, false],
		[Vector3(-0.12, 1.24, -0.27), Vector3(-0.22, 0.34, -0.50), 0.14, false],
		[Vector3(0.15, 1.16, -0.27), Vector3(0.24, 0.20, -0.40), 0.12, true],
	]:
		Mineral.add_growth(s, shard[0], shard[1] * crystal_length, shard[2], crystal, shade, 2, shard[3])


func add_crystal(s: Sculpture, root: Vector3, way: Vector3, width: float, is_broken := false) -> void:
	Mineral.add_shard(s, root, way, width, crystal, is_broken)


func add_forearm(_s: Sculpture, _side: float) -> void:
	pass


func add_rubble(s: Sculpture, places: Array[Vector3]) -> void:
	for index in places.size():
		_paint_slab(s, shade if index % 2 == 0 else rock)
		var width := RUBBLE_SIZE * (0.75 + 0.22 * (index % 3))
		s.boulder(places[index], Vector3(width, width * 0.8, width * 0.9), Vector3(index * 53.0, index * 71.0, index * 37.0))


func _paint_slab(s: Sculpture, color: Color) -> void:
	s.paint(Surface.CRAG, color, 1.0 + growth)


func _add_leg(s: Sculpture, side: float) -> void:
	s.swing_from(HIP_HEIGHT, LEG_SWING * side)
	s.paint(Surface.CRAG, core)
	s.limb(Vector3(0.19 * side, 0.62, 0.0), Vector3(0.235 * side, 0.12, 0.01), 0.105, 0.100)
	_paint_slab(s, shade)
	s.boulder(Vector3(0.215 * side, 0.545, 0.035), Vector3(0.26, 0.19, 0.27), Vector3(-6.0, 14.0 * side, 7.0 * side), 0.94)
	_paint_slab(s, rock)
	s.boulder(Vector3(0.245 * side, 0.305, 0.045), Vector3(0.30, 0.25, 0.29), Vector3(5.0, -13.0 * side, -5.0 * side), 0.84)
	_paint_slab(s, pale)
	s.boulder(Vector3(0.225 * side, 0.375, 0.175), Vector3(0.20, 0.17, 0.11), Vector3(-12.0, 8.0 * side, 9.0 * side), 0.86)
	s.boulder(Vector3(0.225 * side, 0.315, -0.125), Vector3(0.22, 0.20, 0.11), Vector3(9.0, 6.0 * side, -8.0 * side))
	_paint_slab(s, shade)
	s.boulder(Vector3(0.250 * side, 0.085, 0.055), Vector3(0.33, 0.15, 0.36), Vector3(0.0, 9.0 * side, 0.0), 0.88)
	_paint_slab(s, rock)
	for toe in 2:
		s.boulder(Vector3((0.175 + 0.150 * toe) * side, 0.060, 0.265), Vector3(0.135, 0.115, 0.14), Vector3(4.0, 12.0 * (toe - 0.5) * side, 0.0), 0.9)
	s.stop_moving()


func _add_torso(s: Sculpture) -> void:
	s.paint(Surface.CRAG, core)
	s.block(Vector3(0.0, 0.92, 0.0), Vector3(0.34, 0.55, 0.26))
	s.block(Vector3(0.0, 1.28, 0.0), Vector3(0.56, 0.40, 0.36))
	_paint_slab(s, shade)
	s.boulder(Vector3(0.0, 0.71, 0.0), Vector3(0.50, 0.20, 0.36), Vector3(0.0, 8.0, 3.0), 0.92)
	_paint_slab(s, rock)
	s.boulder(Vector3(0.025, 0.855, 0.01), Vector3(0.42, 0.105, 0.36), Vector3(3.0, -14.0, -5.0))
	_paint_slab(s, pale)
	s.boulder(Vector3(-0.020, 0.965, 0.02), Vector3(0.47, 0.090, 0.37), Vector3(-3.0, 12.0, 4.0))
	_paint_slab(s, rock)
	s.boulder(Vector3(-0.195, 1.215, 0.155), Vector3(0.31, 0.37, 0.25), Vector3(5.0, -14.0, 5.0), 1.08)
	_paint_slab(s, shade)
	s.boulder(Vector3(0.205, 1.260, 0.150), Vector3(0.29, 0.27, 0.27), Vector3(7.0, 15.0, -7.0), 1.05)
	_paint_slab(s, pale)
	s.boulder(Vector3(0.185, 1.055, 0.165), Vector3(0.25, 0.125, 0.19), Vector3(-5.0, 12.0, 6.0))
	_paint_slab(s, rock)
	s.boulder(Vector3(0.150, 1.270, -0.170), Vector3(0.34, 0.31, 0.21), Vector3(-7.0, -13.0, -9.0), 1.05)
	_paint_slab(s, pale)
	s.boulder(Vector3(-0.190, 1.300, -0.165), Vector3(0.29, 0.24, 0.22), Vector3(-9.0, 14.0, 8.0))
	_paint_slab(s, shade)
	s.boulder(Vector3(-0.120, 1.080, -0.160), Vector3(0.36, 0.165, 0.19), Vector3(6.0, 5.0, -6.0))
	add_rubble(s, [Vector3(0.235, 0.92, 0.10), Vector3(-0.225, 0.80, 0.13), Vector3(0.05, 0.86, -0.19), Vector3(-0.01, 1.41, 0.23), Vector3(0.18, 1.08, -0.19)])


func _add_shoulders(s: Sculpture) -> void:
	_paint_slab(s, rock)
	s.boulder(Vector3(-0.270, 1.505, -0.030), Vector3(0.40, 0.21, 0.42), Vector3(-6.0, 24.0, 12.0), 0.86)
	_paint_slab(s, shade)
	s.boulder(Vector3(0.265, 1.465, -0.020), Vector3(0.38, 0.17, 0.42), Vector3(-4.0, -18.0, -10.0), 0.9)
	_paint_slab(s, pale)
	s.boulder(Vector3(0.235, 1.580, -0.050), Vector3(0.27, 0.095, 0.29), Vector3(5.0, 21.0, -15.0))
	s.boulder(Vector3(-0.030, 1.545, -0.120), Vector3(0.28, 0.16, 0.25), Vector3(-16.0, 34.0, 0.0), 0.85)
	add_rubble(s, [Vector3(-0.40, 1.61, 0.03), Vector3(0.06, 1.44, -0.24), Vector3(-0.15, 1.60, 0.10)])


func _add_arm(s: Sculpture, side: float) -> void:
	s.swing_from(SHOULDER_HEIGHT, -ARM_SWING * side)
	var elbow := Vector3(0.555 * arm_reach * side, 1.08, 0.0)
	var fist := Vector3(0.570 * arm_reach * side, 0.64, 0.12)
	var middle := elbow.lerp(fist, 0.50)
	s.paint(Surface.CRAG, core)
	s.path([Vector3(0.45 * side, 1.38, 0.0), elbow, fist], [0.105, 0.080, 0.090])
	_paint_slab(s, rock if side > 0.0 else pale)
	s.boulder(Vector3(0.505 * side, 1.385, 0.0), Vector3(0.33, 0.25, 0.37), Vector3(6.0, 14.0 * side, -20.0 * side), 0.84)
	_paint_slab(s, shade)
	s.boulder(Vector3(0.590 * side, 1.260, 0.02), Vector3(0.15, 0.18, 0.27), Vector3(-5.0, 9.0 * side, 11.0 * side))
	_paint_slab(s, rock)
	s.boulder(elbow + Vector3(-0.005 * side, 0.015, 0.0), Vector3(0.20, 0.14, 0.23), Vector3(-10.0, 24.0 * side, 9.0 * side))
	_paint_slab(s, shade if side > 0.0 else rock)
	s.boulder(middle + Vector3(0.0, 0.0, 0.02), Vector3(0.27, 0.25, 0.28), Vector3(-14.0, -12.0 * side, 4.0 * side), 0.80)
	_paint_slab(s, pale)
	s.boulder(middle + Vector3(0.085 * side, 0.03, -0.045), Vector3(0.16, 0.30, 0.21), Vector3(-12.0, 16.0 * side, -8.0 * side), 0.9)
	_paint_slab(s, rock)
	s.boulder(fist + Vector3(0.0, 0.015, -0.01), Vector3(0.27, 0.17, 0.26), Vector3(-8.0, 8.0 * side, 3.0))
	_paint_slab(s, shade)
	for finger in 3:
		s.boulder(fist + Vector3(0.086 * (finger - 1), -0.095, 0.075), Vector3(0.078, 0.15 - 0.02 * absf(finger - 1), 0.105), Vector3(14.0, 6.0 * (finger - 1), 0.0), 1.1)
	add_rubble(s, [elbow + Vector3(0.09 * side, -0.07, 0.07), Vector3(0.43 * side, 1.22, 0.09)])
	add_forearm(s, side)
	s.stop_moving()
