extends RefCounted

const StoneBuilder := preload("res://tools/models/stone_builder.gd")
const SEGMENTS := 8
const HALF_LENGTH := 0.78
const DEPTH := 0.30
const CENTER := 0.9
const THICKNESS := 0.055
const STRING_THICKNESS := 0.014
const STRING_SHADE := 2.2


func build(builder: StoneBuilder) -> void:
	for segment in SEGMENTS:
		var from := _get_place(float(segment) / SEGMENTS)
		var to := _get_place(float(segment + 1) / SEGMENTS)
		var lean := rad_to_deg(atan2(to.z - from.z, to.y - from.y))
		var size := Vector3(THICKNESS, from.distance_to(to) * 1.08, THICKNESS)
		builder.add_block((from + to) * 0.5, size, Vector3(lean, 0.0, 0.0), 1.0, 0.008)
	var length := HALF_LENGTH * 2.0
	var string_size := Vector3(STRING_THICKNESS, length, STRING_THICKNESS)
	builder.add_block(Vector3.UP * CENTER, string_size, Vector3.ZERO, STRING_SHADE, 0.002)


func _get_place(share: float) -> Vector3:
	var height := share * 2.0 - 1.0
	return Vector3(0.0, CENTER + height * HALF_LENGTH, DEPTH * (1.0 - height * height))
