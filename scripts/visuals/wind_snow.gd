extends MultiMeshInstance3D

const REACH := 500.0

@export var flakes: int = 170
@export var material: Material


func _ready() -> void:
	var quad := QuadMesh.new()
	quad.material = material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = quad
	multimesh.instance_count = flakes
	for flake in flakes:
		multimesh.set_instance_transform(flake, Transform3D.IDENTITY)
	custom_aabb = AABB(Vector3.ONE * -REACH, Vector3.ONE * REACH * 2.0)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
