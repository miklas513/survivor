extends RefCounted
class_name SpikeMesh

const KINDS := 4
const WIDTH_SHARE := 0.5
const CORNERS: Array[Vector2] = [
	Vector2(-0.5, 0.0), Vector2(-0.5, 1.0), Vector2(0.5, 1.0), Vector2(0.5, 0.0)
]


static func create_ring(count: int, height: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in count:
		var root := Vector3.FORWARD.rotated(Vector3.UP, TAU * float(index) / float(count))
		tool.set_color(Color(float(index % KINDS) / KINDS, 0.0, 0.0))
		_add_picture(tool, root, Vector2(height * WIDTH_SHARE, height))
	tool.index()
	var mesh := tool.commit()
	mesh.custom_aabb = AABB(Vector3(-1.0, 0.0, -1.0), Vector3(2.0, 0.0, 2.0)).grow(height)
	return mesh


static func _add_picture(tool: SurfaceTool, root: Vector3, size: Vector2) -> void:
	for corner: int in [0, 1, 2, 0, 2, 3]:
		var place := CORNERS[corner]
		tool.set_uv(Vector2(place.x + 0.5, 1.0 - place.y))
		tool.set_uv2(place * size)
		tool.add_vertex(root)
