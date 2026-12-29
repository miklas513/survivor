extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const SurfaceNet := preload("res://tools/sculpt/surface_net.gd")
const MeshReducer := preload("res://tools/sculpt/mesh_reducer.gd")
const JOINT_SOFTNESS := 0.022
const DRAPE_WIDTH := 0.13
const PACKING := 0.62
const DEPTH_STEP := 0.02
const DEPTH_STRIDE := 8.0
const HEADWEAR_MARK := -1.0
const HALF_CUSTOM := Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT

var _sculpture: Sculpture
var _part: Sculpture
var _points: PackedVector3Array
var _normals: PackedVector3Array
var _roles: PackedColorArray
var _groups: PackedVector2Array
var _indices: PackedInt32Array
var _group_of := PackedInt32Array()
var _area := 0.0


func create_mesh(sculpture: Sculpture) -> ArrayMesh:
	_start(sculpture)
	_add_group(_pick_group(sculpture, 0, sculpture.triangles - sculpture.headwear_triangles))
	if sculpture.headwear_triangles > 0:
		_add_group(_pick_group(sculpture, Sculpture.HEADWEAR, sculpture.headwear_triangles), Color.WHITE, Sculpture.HEADWEAR)
	return _to_mesh(_dress(_unwrap()))


func create_gear(sculpture: Sculpture, groups: Array[Dictionary]) -> ArrayMesh:
	_start(sculpture)
	for index in groups.size():
		_add_group(_pick_group(sculpture, index, groups[index].triangles), groups[index].role, index)
	return _split(_dress(_unwrap()), groups)


func _pick_group(sculpture: Sculpture, group: int, triangles: int) -> Sculpture:
	var part := Sculpture.new()
	part.cell = sculpture.cell
	part.triangles = triangles
	part.pieces = sculpture.pieces.filter(func(piece: Sculpture.Piece) -> bool: return piece.group == group)
	return part


func _start(sculpture: Sculpture) -> void:
	_sculpture = sculpture
	_points = PackedVector3Array()
	_normals = PackedVector3Array()
	_roles = PackedColorArray()
	_groups = PackedVector2Array()
	_indices = PackedInt32Array()
	_area = 0.0


func _add_group(part: Sculpture, role := Color.WHITE, group := 0) -> void:
	_part = part
	var net := SurfaceNet.new(part)
	var weights := PackedFloat32Array()
	for point in net.points:
		weights.append(_get_detail(point))
	var reducer := MeshReducer.new(net.points, net.indices, weights)
	reducer.reduce_to(part.triangles)
	var used := {}
	for index in reducer.indices:
		if not used.has(index):
			used[index] = _points.size()
			_points.append(reducer.points[index])
			_normals.append(net.get_normal(reducer.points[index]))
			_roles.append(role)
			_groups.append(Vector2(group, 0.0))
		_indices.append(used[index])
	for corner in range(0, reducer.indices.size(), 3):
		var a := reducer.points[reducer.indices[corner]]
		var b := reducer.points[reducer.indices[corner + 1]]
		var c := reducer.points[reducer.indices[corner + 2]]
		_area += (b - a).cross(c - a).length() * 0.5


func _get_detail(point: Vector3) -> float:
	var piece := _get_nearest(point)
	return piece.detail * piece.detail


func _get_nearest(point: Vector3) -> Sculpture.Piece:
	var nearest: Sculpture.Piece = _part.pieces[0]
	var shortest := INF
	for piece in _part.pieces:
		if piece.is_carving:
			continue
		var distance := Sculpture.measure(piece, point)
		if distance < shortest:
			shortest = distance
			nearest = piece
	return nearest


func _unwrap() -> Array:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _points
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _roles
	arrays[Mesh.ARRAY_TEX_UV] = _groups
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var error := mesh.lightmap_unwrap(Transform3D.IDENTITY, sqrt(_area / PACKING) / _sculpture.texture_size)
	if error != OK:
		push_error("sculpt_mesher: unwrapping failed with error %d" % error)
	return mesh.surface_get_arrays(0)


func _dress(arrays: Array) -> Array:
	var limbs := PackedVector2Array()
	var steps := PackedVector2Array()
	var custom := PackedByteArray()
	_group_of = PackedInt32Array()
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var atlas: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	custom.resize(points.size() * 8)
	for index in points.size():
		var group := roundi(arrays[Mesh.ARRAY_TEX_UV][index].x)
		_group_of.append(group)
		var joint := _get_joint(points[index], group)
		limbs.append(joint.limb)
		steps.append(joint.step)
		custom.encode_half(index * 8, atlas[index].x)
		custom.encode_half(index * 8 + 2, atlas[index].y)
		custom.encode_half(index * 8 + 4, joint.knee.x)
		custom.encode_half(index * 8 + 6, joint.knee.y)
	arrays[Mesh.ARRAY_TEX_UV] = steps
	arrays[Mesh.ARRAY_TEX_UV2] = limbs
	arrays[Mesh.ARRAY_CUSTOM0] = custom
	arrays[Mesh.ARRAY_TANGENT] = null
	return arrays


func _to_mesh(arrays: Array) -> ArrayMesh:
	_mark_headwear(arrays)
	arrays[Mesh.ARRAY_COLOR] = null
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, HALF_CUSTOM)
	return mesh


func _mark_headwear(arrays: Array) -> void:
	if _sculpture.headwear_triangles == 0:
		return
	var custom: PackedByteArray = arrays[Mesh.ARRAY_CUSTOM0]
	for index in _group_of.size():
		if _group_of[index] == Sculpture.HEADWEAR:
			custom.encode_half(index * 8 + 6, HEADWEAR_MARK)
	arrays[Mesh.ARRAY_CUSTOM0] = custom


func _split(arrays: Array, groups: Array[Dictionary]) -> ArrayMesh:
	var mesh := ArrayMesh.new()
	var slots: Array[StringName] = []
	for group in groups:
		if group.slot not in slots:
			slots.append(group.slot)
	for slot in slots:
		var part := _pick(arrays, func(index: int) -> bool: return groups[index].slot == slot)
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, part, [], {}, HALF_CUSTOM)
		mesh.surface_set_name(mesh.get_surface_count() - 1, slot)
	return mesh


func _pick(arrays: Array, is_wanted: Callable) -> Array:
	var part := []
	part.resize(Mesh.ARRAY_MAX)
	var kinds := [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2]
	part[Mesh.ARRAY_VERTEX] = PackedVector3Array()
	part[Mesh.ARRAY_NORMAL] = PackedVector3Array()
	part[Mesh.ARRAY_COLOR] = PackedColorArray()
	part[Mesh.ARRAY_TEX_UV] = PackedVector2Array()
	part[Mesh.ARRAY_TEX_UV2] = PackedVector2Array()
	part[Mesh.ARRAY_CUSTOM0] = PackedByteArray()
	part[Mesh.ARRAY_INDEX] = PackedInt32Array()
	var moved := {}
	for index: int in arrays[Mesh.ARRAY_INDEX]:
		if not is_wanted.call(_group_of[index]):
			continue
		if not moved.has(index):
			moved[index] = part[Mesh.ARRAY_VERTEX].size()
			for kind: int in kinds:
				part[kind].append(arrays[kind][index])
			part[Mesh.ARRAY_CUSTOM0].append_array(arrays[Mesh.ARRAY_CUSTOM0].slice(index * 8, index * 8 + 8))
		part[Mesh.ARRAY_INDEX].append(moved[index])
	return part


func _get_joint(point: Vector3, group: int) -> Dictionary:
	var shares: Array[float] = []
	var total := 0.0
	var nearest := INF
	var distances: Array[float] = []
	for piece in _sculpture.pieces:
		var distance := INF if piece.is_carving or piece.group != group else Sculpture.measure(piece, point)
		distances.append(distance)
		nearest = minf(nearest, distance)
	for distance in distances:
		var share := exp(-(distance - nearest) / JOINT_SOFTNESS) if distance < INF else 0.0
		share = share if share > 0.02 else 0.0
		shares.append(share)
		total += share
	var joint := {"limb": Vector2.ZERO, "step": Vector2.ZERO, "knee": Vector2.ZERO}
	var pivots := 0.0
	var pivot_share := 0.0
	var depths := 0.0
	var knees := 0.0
	var knee_share := 0.0
	for index in shares.size():
		var share := shares[index] / total
		if share == 0.0:
			continue
		var piece := _sculpture.pieces[index]
		var along := clampf((piece.turn.inverse() * (point - piece.center)).y / piece.size.y * 0.5 + 0.5, 0.0, 1.0)
		joint.limb.x += lerpf(piece.swing.x, piece.swing_end, along) * share
		joint.limb.x += piece.drape * clampf(point.x / DRAPE_WIDTH, -1.0, 1.0) * (1.0 - along) * share
		joint.knee.x += piece.knee.x * share
		joint.step.x += piece.bob * share
		joint.step.y += piece.flap.x * share
		var pivot := piece.flap.y if piece.flap.x != 0.0 else piece.swing.y
		if pivot != 0.0:
			pivots += pivot * share
			depths += piece.pivot_depth * share
			pivot_share += share
		if piece.knee.y != 0.0:
			knees += piece.knee.y * share
			knee_share += share
	if pivot_share > 0.0:
		joint.limb.y = pivots / pivot_share
		joint.step.x += DEPTH_STRIDE * roundf(depths / pivot_share / DEPTH_STEP)
	if knee_share > 0.0:
		joint.knee.y = knees / knee_share
	return joint
