extends Control
class_name Minimap

const REFRESH_INTERVAL := 0.1
const EDGE_MARGIN := 7.0
const PLAYER_MARKER_LENGTH := 7.0
const PLAYER_MARKER_WIDTH := 5.0
const PLAYER_OUTLINE := 3.0
const PLAYER_OUTLINE_COLOR := Color(0.03, 0.018, 0.01)

@export var view_radius: float = 32.0
@export var layers: Array[MinimapLayer] = []
@export var background: Texture2D
@export var background_tint := Color(1.0, 1.0, 1.0, 0.85)
@export var frame: Texture2D
@export var player_color: Color = Color(1.0, 0.95, 0.82)

var _player: Node3D = null
var _refresh_left: float = 0.0
var _markers: Dictionary[StringName, PackedVector2Array] = {}


func _process(delta: float) -> void:
	_refresh_left -= delta
	if _refresh_left > 0.0:
		return
	_refresh_left = REFRESH_INTERVAL
	_collect_markers()
	queue_redraw()


func get_marker_count(group: StringName) -> int:
	return _markers.get(group, PackedVector2Array()).size()


func project(world_position: Vector3) -> Vector2:
	if not _find_player():
		return size * 0.5
	var offset := world_position - _player.global_position
	var on_map := Vector2(offset.x, offset.z) * (_map_radius() / view_radius)
	return size * 0.5 + on_map.limit_length(_map_radius())


func _map_radius() -> float:
	return size.x * 0.5 - EDGE_MARGIN


func _find_player() -> bool:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	return _player != null


func _collect_markers() -> void:
	_markers.clear()
	if not _find_player():
		return
	for layer in layers:
		_markers[layer.group] = _positions_in(layer)


func _positions_in(layer: MinimapLayer) -> PackedVector2Array:
	var positions := PackedVector2Array()
	for node: Node3D in get_tree().get_nodes_in_group(layer.group):
		if node.is_in_group(layer.excluded_group):
			continue
		var offset := node.global_position - _player.global_position
		var is_near := Vector2(offset.x, offset.z).length() <= view_radius
		if is_near or layer.keep_at_edge:
			positions.append(project(node.global_position))
	return positions


func _draw() -> void:
	var area := Rect2(Vector2.ZERO, size)
	draw_texture_rect(background, area, false, background_tint)
	for layer in layers:
		for marker in _markers.get(layer.group, PackedVector2Array()):
			_draw_marker(marker, layer)
	_draw_player(size * 0.5)
	draw_texture_rect(frame, area, false)


func _draw_marker(center: Vector2, layer: MinimapLayer) -> void:
	var extent := Vector2.ONE * layer.marker_size
	draw_rect(Rect2(center - extent * 0.5, extent), layer.color)


func _draw_player(center: Vector2) -> void:
	var points := PackedVector2Array(
		[
			center + Vector2(0.0, -PLAYER_MARKER_LENGTH),
			center + Vector2(PLAYER_MARKER_WIDTH, PLAYER_MARKER_WIDTH),
			center + Vector2(-PLAYER_MARKER_WIDTH, PLAYER_MARKER_WIDTH),
		]
	)
	var outline := points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, PLAYER_OUTLINE_COLOR, PLAYER_OUTLINE, true)
	draw_colored_polygon(points, player_color)
