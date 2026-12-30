extends RefCounted
class_name SpikeMesh

const SIDES := 5
const BEND_SHARE := 0.5
const BEND_WIDTH := 0.62


static func create_ring(count: int, height: float, width: float, lean: float) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in count:
		var outward := Vector3.FORWARD.rotated(Vector3.UP, TAU * float(index) / float(count))
		var tip := outward * (1.0 + lean) + Vector3.UP * height
		_add_spike(tool, outward, outward + Vector3.UP * height * BEND_SHARE, tip, width)
	tool.generate_normals()
	return tool.commit()


static func _add_spike(
	tool: SurfaceTool, foot: Vector3, bend: Vector3, tip: Vector3, width: float
) -> void:
	for side in SIDES:
		var from := Vector3.RIGHT.rotated(Vector3.UP, TAU * float(side) / SIDES) * width
		var to := Vector3.RIGHT.rotated(Vector3.UP, TAU * float(side + 1) / SIDES) * width
		var bend_from := bend + from * BEND_WIDTH
		var bend_to := bend + to * BEND_WIDTH
		_add_triangle(tool, [foot + from, bend_from, foot + to], [0.0, BEND_SHARE, 0.0])
		_add_triangle(tool, [foot + to, bend_from, bend_to], [0.0, BEND_SHARE, BEND_SHARE])
		_add_triangle(tool, [bend_from, tip, bend_to], [BEND_SHARE, 1.0, BEND_SHARE])


static func _add_triangle(
	tool: SurfaceTool, corners: Array[Vector3], heights: Array[float]
) -> void:
	for corner in corners.size():
		tool.set_color(Color(heights[corner], 0.0, 0.0))
		tool.add_vertex(corners[corner])
