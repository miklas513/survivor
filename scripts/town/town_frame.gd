extends RefCounted
class_name TownFrame

const PICTURE_SIZE := Vector2(1760.0, 960.0)
const SAFE_AREA := Rect2(240.0, 120.0, 1280.0, 720.0)


static func fit(view_size: Vector2, insets := Vector4.ZERO) -> Transform2D:
	var free := Rect2(
		insets.x, 0.0, view_size.x - insets.x - insets.z, view_size.y - insets.w
	)
	var fitting := minf(free.size.x / SAFE_AREA.size.x, free.size.y / SAFE_AREA.size.y)
	var covering := maxf(view_size.x / PICTURE_SIZE.x, view_size.y / PICTURE_SIZE.y)
	var zoom := maxf(fitting, covering)
	var origin := Vector2(
		free.get_center().x - SAFE_AREA.get_center().x * zoom,
		minf(
			free.get_center().y - SAFE_AREA.get_center().y * zoom,
			free.end.y - SAFE_AREA.end.y * zoom
		)
	)
	return Transform2D(0.0, Vector2(zoom, zoom), 0.0, origin.clamp(view_size - PICTURE_SIZE * zoom, Vector2.ZERO))
