extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDES := Sculpture.SIDES
const PLATE := Color(0.95, 0.0, 0.0)
const TRIM := Color(1.0, 1.0, 0.0)
const GEM := Color(1.0, 0.0, 1.0)
const OWN := Color(1.0, 0.0, 0.0, 0.0)
const LEATHER := Color(0.30, 0.19, 0.11)
const WORN_METAL := Color(0.80, 0.80, 0.80)
const BRIGHT_METAL := Color(0.92, 0.92, 0.92)

var hip_height := 0.92
var knee_height := 0.5
var shoulder_height := 1.43
var leg_swing := 0.6
var knee_bend := 0.75
var arm_swing := 0.32

var torso := Vector3(0.0, 1.21, 0.022)
var torso_radii := Vector3(0.196, 0.185, 0.158)
var shoulder := Vector3(0.235, 1.425, 0.0)
var shoulder_radii := Vector3(0.118, 0.082, 0.126)
var belt_radii := Vector2(0.176, 0.152)
var wrist := Vector3(0.325, 1.045, 0.150)
var elbow := Vector3(0.30, 1.125, 0.0)
var hand := Vector3(0.335, 1.02, 0.225)
var bracer_radii := Vector2(0.066, 0.058)
var staff_share := 1.0
var shin_top := 0.40
var shin_radii := Vector2(0.092, 0.072)
var pendant := Vector3(0.0, 1.31, 0.185)
var collar_radii := Vector2(0.14, 0.15)

var groups: Array[Dictionary] = []

var _s: Sculpture


func build(sculpture: Sculpture) -> void:
	_s = sculpture
	_s.cell = 0.0115
	_s.texture_size = 512
	add_helmet()
	add_chest()
	add_gloves()
	add_boots()
	add_amulet()
	add_weapon()


func add_helmet() -> void:
	push_error("gear_recipe: every hero needs an own helmet")


func add_chest() -> void:
	start_plate(&"chest", 240)
	_s.melt(0.02)
	_s.egg(torso, torso_radii)
	_s.limb(torso + Vector3(0.0, -0.11, torso_radii.z * 0.88), torso + Vector3(0.0, 0.10, torso_radii.z * 0.86), 0.026, 0.018)
	_s.melt(0.0)
	for side in SIDES:
		on_arm(side, _get_share(side))
		var place := mirror(shoulder, side)
		_s.egg(place, shoulder_radii, Vector3(0.0, 0.0, -24.0 * side))
		_s.egg(place + Vector3(0.028 * side, -0.052, 0.0), shoulder_radii * Vector3(0.88, 0.80, 0.90), Vector3(0.0, 0.0, -30.0 * side))
	start_trim(&"chest", 170)
	_s.hoop(torso - Vector3(0.0, torso_radii.y * 0.62, 0.0), Vector2(torso_radii.x, torso_radii.z) * 0.80, 0.013)
	for side in SIDES:
		on_arm(side, _get_share(side))
		var place := mirror(shoulder, side)
		_s.hoop(place + Vector3(0.008 * side, -0.026, 0.0), Vector2(shoulder_radii.x, shoulder_radii.z) * 0.96, 0.011, Vector3(0.0, 0.0, -24.0 * side))


func add_gloves() -> void:
	start_plate(&"gloves", 140)
	for side in SIDES:
		on_arm(side, _get_share(side))
		_s.limb(mirror(elbow, side), mirror(wrist, side), bracer_radii.x, bracer_radii.y)
		_s.egg(mirror(hand, side) + Vector3(0.0, 0.014, 0.0), Vector3(0.050, 0.044, 0.054))
	start_trim(&"gloves", 80)
	for side in SIDES:
		on_arm(side, _get_share(side))
		_s.hoop(mirror(elbow.lerp(wrist, 0.12), side), Vector2.ONE * bracer_radii.x, 0.011, Vector3(68.0, 0.0, 0.0))


func add_boots() -> void:
	start_plate(&"boots", 160)
	for side in SIDES:
		on_shin(side)
		_s.melt(0.015)
		_s.limb(Vector3(0.14 * side, shin_top, 0.0), Vector3(0.145 * side, 0.12, -0.015), shin_radii.x, shin_radii.y)
		_s.limb(Vector3(0.145 * side, 0.072, -0.052), Vector3(0.17 * side, 0.058, 0.18), 0.073, 0.052)
		_s.melt(0.0)
	start_trim(&"boots", 80)
	for side in SIDES:
		on_shin(side)
		_s.hoop(Vector3(0.14 * side, shin_top, 0.0), Vector2.ONE * shin_radii.x, 0.011)
		_s.hoop(Vector3(0.143 * side, 0.20, -0.010), Vector2.ONE * (shin_radii.y + 0.007), 0.010)


func add_shoes() -> void:
	start_plate(&"boots", 120)
	for side in SIDES:
		on_leg(side)
		_s.limb(Vector3(0.12 * side, 0.068, -0.035), Vector3(0.148 * side, 0.056, 0.23), 0.068, 0.048)
	start_trim(&"boots", 60)
	for side in SIDES:
		on_leg(side)
		_s.limb(Vector3(0.147 * side, 0.09, 0.19), Vector3(0.152 * side, 0.10, 0.275), 0.022, 0.010)


func add_amulet() -> void:
	start_trim(&"amulet", 110)
	_s.hoop(Vector3(0.0, 1.41, 0.045), collar_radii, 0.010, Vector3(30.0, 0.0, 0.0))
	_s.egg(pendant, Vector3(0.036, 0.044, 0.016))
	start_gem(&"amulet")
	_s.egg(pendant + Vector3(0.0, 0.0, 0.013), Vector3(0.023, 0.030, 0.014))


func mirror(place: Vector3, side: float) -> Vector3:
	return Vector3(place.x * side, place.y, place.z)


func hold(way: Vector3, side: float) -> void:
	on_arm(side)
	var up := way.normalized()
	var across := (Vector3.RIGHT - up * up.x).normalized()
	_s.place(Transform3D(Basis(across, up, across.cross(up)), mirror(hand, side)))


func let_go() -> void:
	_s.reset_place()


func start_own(slot: StringName, triangles: int) -> void:
	_start(slot, OWN, triangles)


func _get_share(side: float) -> float:
	return staff_share if side > 0.0 else 1.0


func add_weapon() -> void:
	push_error("gear_recipe: every hero needs an own weapon ornament")


func start_plate(slot: StringName, triangles: int) -> void:
	_start(slot, PLATE, triangles)
	_s.paint(Surface.METAL, WORN_METAL)


func start_trim(slot: StringName, triangles: int) -> void:
	_start(slot, TRIM, triangles)
	_s.paint(Surface.METAL, BRIGHT_METAL)


func start_gem(slot: StringName, triangles := 40) -> void:
	_start(slot, GEM, triangles)
	_s.paint(Surface.VOID, Color(0.8, 0.8, 0.8))


func on_arm(side: float, share := 1.0) -> void:
	_s.swing_from(shoulder_height, -arm_swing * side * share)


func on_leg(side: float) -> void:
	_s.swing_from(hip_height, leg_swing * side)


func on_shin(side: float) -> void:
	on_leg(side)
	_s.bend_from(knee_height, knee_bend * side)


func _start(slot: StringName, role: Color, triangles: int) -> void:
	_s.group = groups.size()
	_s.reset_place()
	_s.melt(0.0)
	_s.stop_moving()
	_s.bob_with_steps()
	groups.append({"slot": slot, "role": role, "triangles": triangles})
