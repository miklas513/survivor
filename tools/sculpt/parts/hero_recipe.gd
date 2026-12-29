extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const LEATHER := Color(0.30, 0.19, 0.11)
const BRASS := Color(0.70, 0.50, 0.22)
const STEEL := Color(0.62, 0.65, 0.70)
const SOCKET := Color(0.14, 0.08, 0.07)
const HIP_HEIGHT := 0.92
const KNEE_HEIGHT := 0.5
const SHOULDER_HEIGHT := 1.42
const STAFF_SHARE := 0.35
const HAND := Vector3(0.335, 1.02, 0.225)

var leg_swing := 0.6
var knee_bend := 0.75
var arm_swing := 0.4

var _s: Sculpture


func start(sculpture: Sculpture, triangles := 1750, headwear_triangles := 0) -> void:
	_s = sculpture
	_s.cell = 0.0135
	_s.triangles = triangles
	_s.headwear_triangles = headwear_triangles
	_s.texture_size = 512


func add_headwear(build_it: Callable) -> void:
	_s.group = Sculpture.HEADWEAR
	_s.melt(0.0)
	build_it.call()
	_s.group = 0
	_s.melt(0.0)


func add_robe_shoe(side: float, color := LEATHER) -> void:
	_s.swing_from(HIP_HEIGHT, leg_swing * side)
	_s.paint(Surface.LEATHER, color)
	_s.limb(Vector3(0.12 * side, 0.42, 0.0), Vector3(0.12 * side, 0.1, -0.01), 0.07, 0.055)
	_s.limb(Vector3(0.12 * side, 0.06, -0.03), Vector3(0.145 * side, 0.045, 0.2), 0.06, 0.04)
	_s.stop_moving()


func add_booted_leg(side: float, trousers: Color, boot := LEATHER, thickness := 1.0) -> void:
	_s.swing_from(HIP_HEIGHT, leg_swing * side)
	_s.melt(0.02)
	_s.paint(Surface.CLOTH, trousers, 1.2)
	_s.limb(Vector3(0.10 * side, 0.92, 0.0), Vector3(0.14 * side, 0.54, 0.03), 0.105 * thickness, 0.082 * thickness)
	_s.bend_from(KNEE_HEIGHT, knee_bend * side)
	_s.limb(Vector3(0.14 * side, 0.52, 0.03), Vector3(0.14 * side, 0.36, 0.0), 0.080 * thickness, 0.070 * thickness)
	_s.paint(Surface.LEATHER, boot)
	_s.melt(0.0)
	_s.limb(Vector3(0.14 * side, 0.40, 0.0), Vector3(0.145 * side, 0.10, -0.015), 0.086 * thickness, 0.062 * thickness)
	_s.hoop(Vector3(0.14 * side, 0.41, 0.0), Vector2(0.083, 0.083) * thickness, 0.018)
	_s.melt(0.015)
	_s.limb(Vector3(0.145 * side, 0.062, -0.05), Vector3(0.17 * side, 0.05, 0.17), 0.064 * thickness, 0.044 * thickness)
	_s.melt(0.0)
	_s.stop_moving()


func add_robe(color: Color, panel: Color, width: float, folds := Vector2(9.0, 0.045)) -> void:
	_s.drape_from(HIP_HEIGHT, leg_swing * 0.85)
	_s.paint(Surface.CLOTH, color)
	_s.skirt(Vector3(0.0, 0.1, -0.02), Vector3(0.0, 1.0, 0.0), width, 0.155, 0.88, folds)
	_s.paint(Surface.CLOTH, panel)
	_s.block(Vector3(0.0, 0.60, width * 0.58), Vector3(0.18, 0.78, 0.045), Vector3(-10.0, 0.0, 0.0), 0.7)
	_s.stop_moving()
	_s.paint(Surface.CLOTH, color)
	_s.melt(0.04)
	_s.egg(Vector3(0.0, 1.2, 0.0), Vector3(0.185, 0.27, 0.14))
	_s.melt(0.0)


func add_belt(radii: Vector2, buckle: Color) -> void:
	_s.paint(Surface.LEATHER, LEATHER)
	_s.hoop(Vector3(0.0, 0.99, 0.0), radii, 0.026)
	_s.paint(Surface.METAL, buckle)
	_s.block(Vector3(0.0, 0.99, radii.y + 0.008), Vector3(0.08, 0.07, 0.03))


func add_cape(color: Color, bottom: float, width: float) -> void:
	_s.drape_from(HIP_HEIGHT, 0.2)
	_s.paint(Surface.CLOTH, color)
	_s.skirt(Vector3(0.0, bottom, -0.26), Vector3(0.0, 1.45, -0.08), width, 0.19, 0.36, Vector2(8.0, 0.045))
	_s.stop_moving()


func add_face(skin: Color, eye: Color, is_slender := false) -> void:
	var width := 0.080 if is_slender else 0.088
	_s.refine(1.5)
	_s.paint(Surface.SKIN, skin, 0.6)
	_s.melt(0.02)
	_s.limb(Vector3(0.0, 1.42, -0.01), Vector3(0.0, 1.54, 0.01), 0.055, 0.055)
	_s.egg(Vector3(0.0, 1.645, 0.02), Vector3(width, 0.118, 0.105))
	_s.egg(Vector3(0.0, 1.565, 0.06), Vector3(width * 0.62, 0.052, 0.062))
	_s.limb(Vector3(0.0, 1.665, 0.117), Vector3(0.0, 1.615, 0.146), 0.014, 0.019)
	_s.melt(0.012)
	for side in SIDES:
		_s.limb(Vector3(0.016 * side, 1.692, 0.117), Vector3(0.062 * side, 1.698, 0.098), 0.014, 0.010)
	_s.paint(Surface.VOID, SOCKET)
	_s.carve(func() -> void:
		for side in SIDES:
			_s.egg(Vector3(0.036 * side, 1.665, 0.122), Vector3(0.022, 0.012, 0.022))
		_s.egg(Vector3(0.0, 1.578, 0.128), Vector3(0.026, 0.005, 0.02))
	)
	_s.melt(0.0)
	_s.paint(Surface.GLOW, eye)
	for side in SIDES:
		_s.egg(Vector3(0.036 * side, 1.665, 0.107), Vector3(0.010, 0.009, 0.010))
	_s.refine(1.0)


func add_hair(color: Color, length: float, volume := 1.0) -> void:
	_s.refine(1.2)
	_s.paint(Surface.FUR, color)
	_s.melt(0.02)
	_s.egg(Vector3(0.0, 1.70, -0.025), Vector3(0.104, 0.105, 0.112) * volume)
	_s.path(
		[Vector3(0.0, 1.68, -0.08), Vector3(0.0, 1.50, -0.13), Vector3(0.0, 1.50 - length * 0.6, -0.17), Vector3(0.0, 1.50 - length, -0.17)],
		[0.10 * volume, 0.11 * volume, 0.10 * volume, 0.03], 0.62
	)
	for side in SIDES:
		_s.limb(Vector3(0.074 * side, 1.68, -0.02), Vector3(0.085 * side, 1.47, -0.06), 0.045, 0.055)
		_s.path(
			[Vector3(0.045 * side, 1.76, 0.07), Vector3(0.095 * side, 1.66, 0.05), Vector3(0.115 * side, 1.48, 0.075), Vector3(0.105 * side, 1.46 - length * 0.62, 0.135)],
			[0.028, 0.034, 0.038 * volume, 0.010]
		)
	_s.melt(0.0)
	_s.refine(1.0)


func add_sleeved_arm(side: float, cloth: Color, cuff: Color, skin: Color, share := 1.0) -> void:
	_s.swing_from(SHOULDER_HEIGHT, -arm_swing * side * share)
	var elbow := Vector3(0.29 * side, 1.13, -0.03)
	var wrist := Vector3(0.315 * side, 1.045, 0.16)
	_s.paint(Surface.CLOTH, cloth)
	_s.melt(0.02)
	_s.limb(Vector3(0.2 * side, 1.4, 0.0), elbow, 0.072, 0.066)
	_s.limb(elbow, wrist, 0.066, 0.086)
	_s.limb(Vector3(0.305 * side, 1.08, 0.1), Vector3(0.32 * side, 0.90, 0.12), 0.07, 0.028)
	_s.melt(0.0)
	_s.paint(Surface.CLOTH, cuff)
	_s.hoop(wrist, Vector2(0.080, 0.080), 0.017, Vector3(68.0, 0.0, 0.0))
	_s.paint(Surface.VOID, SOCKET)
	_s.egg(wrist + Vector3(0.0, 0.0, 0.012), Vector3(0.074, 0.074, 0.074))
	add_hand(side, wrist, skin)
	_s.stop_moving()


func add_hand(side: float, wrist: Vector3, skin: Color, surface := Surface.SKIN) -> void:
	_s.paint(surface, skin)
	_s.limb(wrist, Vector3(HAND.x * side, HAND.y, HAND.z), 0.032, 0.044)


func hold(way: Vector3, side: float, share := 1.0) -> void:
	_s.swing_from(SHOULDER_HEIGHT, -arm_swing * side * share)
	var up := way.normalized()
	var across := Vector3.RIGHT - up * up.x
	across = across.normalized()
	_s.place(Transform3D(Basis(across, up, across.cross(up)), Vector3(HAND.x * side, HAND.y, HAND.z)))


func let_go() -> void:
	_s.reset_place()
	_s.stop_moving()
