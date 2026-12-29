extends "res://tools/sculpt/parts/wraith.gd"

const Mineral := preload("res://tools/sculpt/parts/mineral.gd")
const ICE := Color(0.11, 0.27, 0.36)
const FAN: Array[Vector4] = [Vector4(0.0, 0.46, -0.16, 0.085), Vector4(-0.20, 0.40, -0.14, 0.075), Vector4(0.21, 0.36, -0.15, 0.078), Vector4(-0.36, 0.22, -0.10, 0.066), Vector4(0.37, 0.25, -0.10, 0.064)]


func _init() -> void:
	cloth = Color(0.36, 0.41, 0.45)
	shroud = Color(0.20, 0.25, 0.30)
	bone = Color(0.62, 0.68, 0.70)
	hollow = Color(0.01, 0.02, 0.03)
	glow = Color(0.70, 0.96, 1.0)
	size = 0.93
	triangles = 1250


func add_face(s: Sculpture) -> void:
	super(s)
	for index in FAN.size():
		var shard := FAN[index]
		var root := Vector3(shard.x * 0.42, 1.36, -0.10)
		Mineral.add_shard(s, root, Vector3(shard.x, shard.y, shard.z), shard.w, ICE, index == 1)
	for side in SIDES:
		for icicle in 3:
			var root := Vector3((0.10 + 0.055 * icicle) * side, 1.20 - 0.05 * icicle, 0.105 - 0.03 * icicle)
			s.paint(Surface.MINERAL, ICE.lightened(0.10))
			s.spar(root, root + Vector3(0.0, -0.17 + 0.03 * icicle, 0.0), 0.036, 0.030, 0.8)


func get_look() -> Dictionary:
	return {"brightness": 1.5, "eye_glow": 1.9, "veil_color": Color(0.50, 0.66, 0.76), "veil_strength": 0.7}
