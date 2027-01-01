extends Node2D
class_name TownSmoke

const PLUME_SIZE := Vector2(110.0, 190.0)
const PLUME_ROOT := Vector2(0.24, 0.97)

@export var noise: Texture2D
@export var chimneys: PackedVector3Array


func _draw() -> void:
	for index in chimneys.size():
		var chimney := chimneys[index]
		var plume := PLUME_SIZE * chimney.z
		var corner := Vector2(chimney.x, chimney.y) - plume * PLUME_ROOT
		draw_texture_rect(
			noise, Rect2(corner, plume), false, Color(float(index) / chimneys.size(), 1.0, 1.0)
		)
