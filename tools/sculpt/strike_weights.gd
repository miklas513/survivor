extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const SculptMesher := preload("res://tools/sculpt/sculpt_mesher.gd")
const PARTS_PER_CHANNEL := 4


static func apply(mesh: ArrayMesh, recipe: RefCounted) -> ArrayMesh:
	var sculpture := Sculpture.new()
	recipe.build(sculpture)
	var ramps := _collect_ramps(recipe.get_strikes())
	var arrays := mesh.surface_get_arrays(0)
	var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var inner := PackedByteArray()
	var outer := PackedByteArray()
	for point in points:
		var shares := _get_shares(sculpture, point, ramps)
		for part in shares.size():
			var share := roundi(shares[part] * 255.0)
			if part < PARTS_PER_CHANNEL:
				inner.append(share)
			else:
				outer.append(share)
	arrays[Mesh.ARRAY_CUSTOM1] = inner
	arrays[Mesh.ARRAY_CUSTOM2] = outer
	var armed := ArrayMesh.new()
	armed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, SculptMesher.HALF_CUSTOM)
	return armed


static func _collect_ramps(strikes: Dictionary) -> Dictionary:
	var ramps := {}
	var size: float = strikes.get("size", 1.0)
	if strikes.has("upper_ramp"):
		ramps[Sculpture.Part.UPPER] = [strikes.joints.upper * size, strikes.upper_ramp * size]
	return ramps


static func _get_shares(sculpture: Sculpture, point: Vector3, ramps: Dictionary) -> Array[float]:
	var distances := PackedFloat32Array()
	var nearest := INF
	for piece in sculpture.pieces:
		var distance := INF if piece.is_carving else Sculpture.measure(piece, point)
		distances.append(distance)
		nearest = minf(nearest, distance)
	var shares: Array[float] = []
	shares.resize(Sculpture.Part.size())
	shares.fill(0.0)
	var total := 0.0
	for index in distances.size():
		var share := exp((nearest - distances[index]) / SculptMesher.JOINT_SOFTNESS)
		total += share
		for part in sculpture.pieces[index].parts:
			shares[part] += share
	for part in shares.size():
		shares[part] /= total
		if ramps.has(part):
			shares[part] *= clampf(point.distance_to(ramps[part][0]) / ramps[part][1], 0.0, 1.0)
	return shares
