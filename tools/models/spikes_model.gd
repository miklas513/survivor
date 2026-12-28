extends RefCounted

const SIZE := 3.1
const SPIKES := 4
const STEEL := Color(0.78, 0.74, 0.76)
const RUST := Color(0.6, 0.3, 0.22)


func build(builder: RefCounted) -> void:
	for column in SPIKES:
		for row in SPIKES:
			var place := Vector3(column - 1.5, 0.0, row - 1.5) * SIZE / SPIKES
			builder.add_cone(place + Vector3.UP * 0.5, 0.17, 1.0, STEEL, Vector3.ZERO, 5)
			builder.add_cone(place + Vector3.UP * 0.15, 0.2, 0.3, RUST, Vector3.ZERO, 5)
