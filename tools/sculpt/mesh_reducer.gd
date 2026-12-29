extends RefCounted

const SHARE_PER_PASS := 0.22
const MIN_FACING := 0.25
const EDGE_WEIGHT := 0.0008
const MAX_PASSES := 90
const STALLED_SHARE := 0.05

var points: PackedVector3Array
var indices := PackedInt32Array()

var _weights: PackedFloat32Array
var _triangles: Array[Vector3i] = []
var _around: Array[PackedInt32Array] = []
var _quadrics: Array[PackedFloat64Array] = []
var _alive := 0


func _init(new_points: PackedVector3Array, new_indices: PackedInt32Array, weights: PackedFloat32Array) -> void:
	points = new_points
	_weights = weights
	_around.resize(points.size())
	for vertex in points.size():
		var empty := PackedFloat64Array()
		empty.resize(10)
		_quadrics.append(empty)
		_around[vertex] = PackedInt32Array()
	for corner in range(0, new_indices.size(), 3):
		var triangle := Vector3i(new_indices[corner], new_indices[corner + 1], new_indices[corner + 2])
		for index in 3:
			_around[triangle[index]].append(_triangles.size())
		_triangles.append(triangle)
	_alive = _triangles.size()
	for triangle in _triangles:
		_add_plane(triangle)


func reduce_to(triangle_count: int) -> void:
	for pass_index in MAX_PASSES:
		if _alive <= triangle_count:
			break
		_run_pass(triangle_count)
	for triangle in _triangles:
		if triangle.x >= 0:
			indices.append_array([triangle.x, triangle.y, triangle.z])


func _add_plane(triangle: Vector3i) -> void:
	var a := points[triangle.x]
	var cross := (points[triangle.y] - a).cross(points[triangle.z] - a)
	var area := cross.length()
	if area < 1e-12:
		return
	var n := cross / area
	var d := -n.dot(a)
	for index in 3:
		var share := area * _weights[triangle[index]]
		var q := _quadrics[triangle[index]]
		var terms := [n.x * n.x, n.x * n.y, n.x * n.z, n.x * d, n.y * n.y, n.y * n.z, n.y * d, n.z * n.z, n.z * d, d * d]
		for term in 10:
			q[term] += terms[term] * share
		_quadrics[triangle[index]] = q


func _run_pass(triangle_count: int) -> void:
	var candidates := []
	var seen := {}
	for triangle in _triangles:
		if triangle.x < 0:
			continue
		for index in 3:
			var from := mini(triangle[index], triangle[(index + 1) % 3])
			var to := maxi(triangle[index], triangle[(index + 1) % 3])
			var key := from * 1000003 + to
			if seen.has(key):
				continue
			seen[key] = true
			candidates.append(_rate(from, to))
	candidates.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var budget := mini(maxi(1, int(candidates.size() * SHARE_PER_PASS)), candidates.size())
	var touched := {}
	var collapsed := 0
	for index in candidates.size():
		var is_tired := index >= budget and collapsed > budget * STALLED_SHARE
		if _alive <= triangle_count or is_tired:
			return
		var candidate: Array = candidates[index]
		if touched.has(candidate[1]) or touched.has(candidate[2]):
			continue
		if _collapse(candidate[1], candidate[2], candidate[3]):
			collapsed += 1
			for triangle_index in _around[candidate[1]]:
				var triangle := _triangles[triangle_index]
				for corner in 3:
					touched[triangle[corner]] = true


func _rate(from: int, to: int) -> Array:
	var q := PackedFloat64Array()
	q.resize(10)
	var first := _quadrics[from]
	var second := _quadrics[to]
	for term in 10:
		q[term] = first[term] + second[term]
	var length := points[from].distance_to(points[to])
	var spot := _solve(q, (points[from] + points[to]) * 0.5, length)
	var weight := (_weights[from] + _weights[to]) * 0.5
	return [maxf(_get_error(q, spot), 0.0) + length * length * length * length * EDGE_WEIGHT * weight, from, to, spot]


func _solve(q: PackedFloat64Array, middle: Vector3, length: float) -> Vector3:
	var soft := (q[0] + q[4] + q[7]) * 0.002 + 1e-12
	var basis := Basis(Vector3(q[0] + soft, q[1], q[2]), Vector3(q[1], q[4] + soft, q[5]), Vector3(q[2], q[5], q[7] + soft))
	var scale := q[0] + q[4] + q[7] + 1e-12
	basis = Basis(basis.x / scale, basis.y / scale, basis.z / scale)
	if absf(basis.determinant()) < 1e-10:
		return middle
	var target := (middle * soft - Vector3(q[3], q[6], q[8])) / scale
	var spot := basis.inverse() * target
	if not spot.is_finite() or spot.distance_to(middle) > length * 1.2:
		return middle
	return spot


func _get_error(q: PackedFloat64Array, p: Vector3) -> float:
	return (
		q[0] * p.x * p.x + 2.0 * q[1] * p.x * p.y + 2.0 * q[2] * p.x * p.z + 2.0 * q[3] * p.x
		+ q[4] * p.y * p.y + 2.0 * q[5] * p.y * p.z + 2.0 * q[6] * p.y
		+ q[7] * p.z * p.z + 2.0 * q[8] * p.z + q[9]
	)


func _collapse(from: int, to: int, spot: Vector3) -> bool:
	if _count_shared_neighbours(from, to) != _count_shared_triangles(from, to) or _would_flip(from, to, spot) or _would_flip(to, from, spot):
		return false
	points[from] = spot
	_weights[from] = maxf(_weights[from], _weights[to])
	var first := _quadrics[from]
	var second := _quadrics[to]
	for term in 10:
		first[term] += second[term]
	_quadrics[from] = first
	var kept := PackedInt32Array()
	for triangle_index in _around[from]:
		var triangle := _triangles[triangle_index]
		if _has(triangle, to):
			_triangles[triangle_index] = Vector3i(-1, -1, -1)
			_alive -= 1
		else:
			kept.append(triangle_index)
	for triangle_index in _around[to]:
		var triangle := _triangles[triangle_index]
		if triangle.x < 0:
			continue
		for corner in 3:
			if triangle[corner] == to:
				triangle[corner] = from
		_triangles[triangle_index] = triangle
		kept.append(triangle_index)
	_around[from] = kept
	_around[to] = PackedInt32Array()
	for triangle_index in kept:
		for corner in 3:
			var vertex := _triangles[triangle_index][corner]
			if vertex != from:
				_around[vertex] = _drop_dead(_around[vertex])
	return true


func _drop_dead(list: PackedInt32Array) -> PackedInt32Array:
	var living := PackedInt32Array()
	for triangle_index in list:
		if _triangles[triangle_index].x >= 0:
			living.append(triangle_index)
	return living


func _count_shared_neighbours(from: int, to: int) -> int:
	var near := {}
	for triangle_index in _around[from]:
		for corner in 3:
			near[_triangles[triangle_index][corner]] = true
	var shared := {}
	for triangle_index in _around[to]:
		for corner in 3:
			var vertex := _triangles[triangle_index][corner]
			if vertex != from and vertex != to and near.has(vertex):
				shared[vertex] = true
	return shared.size()


func _count_shared_triangles(from: int, to: int) -> int:
	var count := 0
	for triangle_index in _around[from]:
		count += 1 if _has(_triangles[triangle_index], to) else 0
	return count


func _would_flip(vertex: int, partner: int, spot: Vector3) -> bool:
	for triangle_index in _around[vertex]:
		var triangle := _triangles[triangle_index]
		if _has(triangle, partner):
			continue
		var corners: Array[Vector3] = [points[triangle.x], points[triangle.y], points[triangle.z]]
		var before := (corners[1] - corners[0]).cross(corners[2] - corners[0]).normalized()
		for corner in 3:
			if triangle[corner] == vertex:
				corners[corner] = spot
		var after := (corners[1] - corners[0]).cross(corners[2] - corners[0]).normalized()
		if before.dot(after) < MIN_FACING:
			return true
	return false


func _has(triangle: Vector3i, vertex: int) -> bool:
	return triangle.x == vertex or triangle.y == vertex or triangle.z == vertex
