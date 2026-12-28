extends RefCounted

const PLATE := Color(0.9, 0.0, 0.0)
const DARK_PLATE := Color(0.6, 0.0, 0.0)
const TRIM := Color(1.0, 1.0, 0.0)
const GEM := Color(1.0, 0.0, 1.0)
const SIDES: Array[float] = [-1.0, 1.0]
const RING_SIDES := 10
const RING_HEIGHT := 0.05

var hip_height := 0.45
var shoulder_height := 1.12
var leg_swing := 0.7
var arm_swing := 0.45
var staff_swing := 0.35

var foot := Vector3(0.14, 0.1, 0.17)
var foot_size := Vector3(0.23, 0.19, 0.48)
var hand := Vector3(0.36, 0.75, 0.19)
var hand_size := Vector3(0.2, 0.17, 0.2)
var cuff := Vector3(0.36, 0.84, 0.13)
var cuff_size := Vector3(0.29, 0.07, 0.31)
var shoulder := Vector3(0.38, 1.18, 0.0)
var shoulder_radii := Vector3(0.2, 0.12, 0.23)
var plate := Vector3(0.0, 1.0, 0.2)
var plate_size := Vector3(0.36, 0.3, 0.09)
var necklace := Vector3(0.0, 1.2, 0.0)
var necklace_radii := Vector2(0.34, 0.3)
var pendant := Vector3(0.0, 1.03, 0.3)


func get_slots() -> Dictionary[StringName, Callable]:
	return {
		&"helmet": add_helmet,
		&"chest": add_chest,
		&"gloves": add_gloves,
		&"boots": add_boots,
		&"amulet": add_amulet,
		&"weapon": add_weapon,
	}


func add_helmet(_builder: RefCounted) -> void:
	push_error("hero_gear: every hero needs an own helmet")


func add_weapon(_builder: RefCounted) -> void:
	push_error("hero_gear: every hero needs an own weapon ornament")


func add_chest(builder: RefCounted) -> void:
	builder.bob_with_steps()
	builder.add_tapered_box(plate, plate_size, 1.2, PLATE)
	builder.add_box(plate + Vector3(0.0, plate_size.y * 0.5, 0.0), Vector3(plate_size.x * 1.25, 0.05, plate_size.z * 1.15), TRIM)
	for side in SIDES:
		builder.swing_from(shoulder_height, -arm_swing * side)
		_add_shoulder(builder, side)
		builder.stop_swinging()


func add_gloves(builder: RefCounted) -> void:
	builder.bob_with_steps()
	for side in SIDES:
		builder.swing_from(shoulder_height, -arm_swing * side)
		builder.add_box(_mirror(hand, side), hand_size, PLATE)
		builder.add_box(_mirror(cuff, side), cuff_size, TRIM, Vector3(-22.0, 0.0, 0.0))
		builder.stop_swinging()


func add_boots(builder: RefCounted) -> void:
	for side in SIDES:
		builder.swing_from(hip_height, leg_swing * side)
		var place := _mirror(foot, side)
		builder.add_box(place, foot_size, PLATE)
		var toe := Vector3(0.0, -foot_size.y * 0.15, foot_size.z * 0.5)
		builder.add_box(place + toe, Vector3(foot_size.x * 1.06, foot_size.y * 0.55, 0.07), TRIM)
		builder.stop_swinging()


func add_amulet(builder: RefCounted) -> void:
	builder.bob_with_steps()
	add_ring(builder, necklace, necklace_radii, TRIM)
	builder.add_box(pendant - Vector3(0.0, 0.0, 0.02), Vector3(0.15, 0.15, 0.04), TRIM, Vector3(0.0, 0.0, 45.0))
	builder.add_gem(pendant + Vector3(0.0, 0.0, 0.02), 0.075, 0.2, GEM, 4)


func add_ring(builder: RefCounted, center: Vector3, radii: Vector2, color: Color) -> void:
	builder.add_blob(center, Vector3(radii.x, RING_HEIGHT, radii.y), color, RING_SIDES)


func hold_staff(builder: RefCounted) -> void:
	builder.bob_with_steps()
	builder.swing_from(shoulder_height, -arm_swing * staff_swing)


func _add_shoulder(builder: RefCounted, side: float) -> void:
	var place := _mirror(shoulder, side)
	builder.add_blob(place, shoulder_radii, PLATE, 7)
	var rim := Vector3(shoulder_radii.x * 1.55, 0.05, shoulder_radii.z * 1.55)
	builder.add_box(place - Vector3(0.0, 0.05, 0.0), rim, TRIM)


func _mirror(place: Vector3, side: float) -> Vector3:
	return Vector3(place.x * side, place.y, place.z)
