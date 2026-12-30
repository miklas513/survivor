extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Part := Sculpture.Part
const PART_COUNT := 8
const KINDS: Array[String] = ["blow", "charge", "cast"]
const NAMES := {
	"left_forearm": [Part.LEFT_FOREARM],
	"right_forearm": [Part.RIGHT_FOREARM],
	"forearms": [Part.LEFT_FOREARM, Part.RIGHT_FOREARM],
	"left_arm": [Part.LEFT_ARM],
	"right_arm": [Part.RIGHT_ARM],
	"arms": [Part.LEFT_ARM, Part.RIGHT_ARM],
	"wings": [Part.LEFT_WING, Part.RIGHT_WING],
	"front_legs": [Part.LEFT_WING, Part.RIGHT_WING],
	"jaw": [Part.JAW],
	"upper": [Part.UPPER],
}
const RIGHT_PARTS := [Part.RIGHT_FOREARM, Part.RIGHT_ARM, Part.RIGHT_WING]
const BODY := "body"


static func create_look(strikes: Dictionary) -> Dictionary:
	var size: float = strikes.get("size", 1.0)
	return {
		"strike_height": strikes.bends_between * size,
		"strike_sway": strikes.get("sway", 0.0),
		"part_joints": _place_joints(strikes.get("joints", {}), size),
		"part_wind_ups": _collect_turns(strikes, "wind_up"),
		"part_blows": _collect_turns(strikes, "strike"),
		"body_wind_ups": _collect_bodies(strikes, "wind_up", size),
		"body_blows": _collect_bodies(strikes, "strike", size),
	}


static func _place_joints(joints: Dictionary, size: float) -> PackedVector3Array:
	var places := PackedVector3Array()
	places.resize(PART_COUNT)
	for name: String in joints:
		for part: int in NAMES[name]:
			var mirrored := Vector3(-1.0, 1.0, 1.0) if part in RIGHT_PARTS else Vector3.ONE
			places[part] = joints[name] * mirrored * size
	return places


static func _collect_turns(strikes: Dictionary, moment: String) -> PackedVector3Array:
	var turns := PackedVector3Array()
	turns.resize(PART_COUNT * KINDS.size())
	for kind in KINDS.size():
		var pose: Dictionary = strikes[KINDS[kind]][moment]
		for name: String in pose:
			if name == BODY:
				continue
			for part: int in NAMES[name]:
				var mirrored := Vector3(1.0, -1.0, -1.0) if part in RIGHT_PARTS else Vector3.ONE
				turns[kind * PART_COUNT + part] = pose[name] * mirrored * PI / 180.0
	return turns


static func _collect_bodies(strikes: Dictionary, moment: String, size: float) -> PackedVector4Array:
	var bodies := PackedVector4Array()
	for kind in KINDS:
		var pose: Vector4 = strikes[kind][moment].get(BODY, Vector4.ZERO)
		bodies.append(Vector4(deg_to_rad(pose.x), deg_to_rad(pose.y), pose.z * size, pose.w * size))
	return bodies
