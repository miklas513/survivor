extends RefCounted
class_name SpikeMesh

const SIDES := 4
const TIP_COLOR := Color.WHITE
const BASE_COLOR := Color(0.45, 0.45, 0.45)


static func create_ring(count: int, height: float, width: float, lean: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in count:
		var outward := Vector3.FORWARD.rotated(Vector3.UP, TAU * float(index) / float(count))
		_add_spike(tool, outward, outward * (1.0 + lean) + Vector3.UP * height, width)
	return tool.commit()


static func _add_spike(tool: SurfaceTool, foot: Vector3, tip: Vector3, width: float) -> void:
	for side in SIDES:
		var from := Vector3.RIGHT.rotated(Vector3.UP, TAU * float(side) / SIDES) * width
		var to := Vector3.RIGHT.rotated(Vector3.UP, TAU * float(side + 1) / SIDES) * width
		tool.set_color(BASE_COLOR)
		tool.add_vertex(foot + from)
		tool.add_vertex(foot + to)
		tool.set_color(TIP_COLOR)
		tool.add_vertex(tip)
