extends RefCounted

const Sculpture := preload("res://tools/sculpt/sculpture.gd")
const Surface := Sculpture.Surface
const SIDE_SHARDS: Array[Vector3] = [Vector3(0.62, 0.52, 0.62), Vector3(-0.70, 0.36, 0.72), Vector3(0.15, 0.28, 0.80)]


static func add_shard(s: Sculpture, root: Vector3, way: Vector3, width: float, color: Color, is_broken := false) -> void:
	s.paint(Surface.MINERAL, color)
	s.spar(root - way * 0.12, root + way, width, width * 0.78, 0.34, is_broken)


static func add_growth(s: Sculpture, root: Vector3, way: Vector3, width: float, color: Color, rock: Color, sides := 2, is_broken := false) -> void:
	add_shard(s, root, way, width, color, is_broken)
	var across := way.cross(Vector3.BACK if absf(way.normalized().z) < 0.8 else Vector3.RIGHT).normalized()
	var ahead := across.cross(way).normalized()
	for index in sides:
		var side := SIDE_SHARDS[index]
		var out := (across * side.x + ahead * side.z * (1.0 if index % 2 == 0 else -1.0)) * width
		add_shard(s, root + out * 0.55, way * side.y + out * 0.55, width * 0.55, color.darkened(0.2 * index), index == 1)
	s.paint(Surface.CRAG, rock)
	for index in 3:
		var angle := TAU * index / 3.0 + width * 40.0
		var out := (across * cos(angle) + ahead * sin(angle)) * width * 0.62
		s.boulder(root + out + way * 0.04, Vector3(0.80, 0.62, 0.70) * width, Vector3(index * 50.0, index * 77.0, index * 31.0))
