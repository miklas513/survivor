extends StyleBox
class_name BakedStyleBox

@export var texture: Texture2D
@export var region := Rect2()
@export var border := Vector4.ZERO
@export var overhang := Vector4.ZERO
@export var pixels_per_unit: float = 1.5
@export var tint := Color.WHITE
@export var is_cropped_to_height: bool = false


func _draw(canvas_item: RID, rect: Rect2) -> void:
	if texture == null:
		return
	var area := _get_draw_rect(rect)
	var part := _get_region()
	var source := part.size
	var inner_height := (source.y / pixels_per_unit) - border.y - border.w
	if is_cropped_to_height:
		inner_height = minf(inner_height, maxf(area.size.y - border.y - border.w, 0.0))
	var target_x := _split(area.position.x, area.size.x, border.x, border.z)
	var target_y := _split(area.position.y, area.size.y, border.y, border.w)
	var source_x := _split(
		part.position.x, source.x, border.x * pixels_per_unit, border.z * pixels_per_unit
	)
	var source_y := _split(
		part.position.y, source.y, border.y * pixels_per_unit, border.w * pixels_per_unit
	)
	for row in 3:
		var source_height := source_y[row + 1] - source_y[row]
		if row == 1:
			source_height = inner_height * pixels_per_unit
		for column in 3:
			_draw_piece(
				canvas_item,
				Rect2(
					target_x[column],
					target_y[row],
					target_x[column + 1] - target_x[column],
					target_y[row + 1] - target_y[row]
				),
				Rect2(
					source_x[column],
					source_y[row],
					source_x[column + 1] - source_x[column],
					source_height
				)
			)


func _get_region() -> Rect2:
	return region if region.has_area() else Rect2(Vector2.ZERO, texture.get_size())


func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect.grow_individual(overhang.x, overhang.y, overhang.z, overhang.w)


func _draw_piece(canvas_item: RID, target: Rect2, source: Rect2) -> void:
	if target.has_area() and source.has_area():
		RenderingServer.canvas_item_add_texture_rect_region(
			canvas_item, target, texture.get_rid(), source, tint
		)


func _split(from: float, length: float, first: float, last: float) -> PackedFloat32Array:
	var share := minf(1.0, length / maxf(first + last, 0.001))
	return PackedFloat32Array(
		[from, from + first * share, from + length - last * share, from + length]
	)
