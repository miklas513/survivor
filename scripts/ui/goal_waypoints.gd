extends Control
class_name GoalWaypoints

const BEACON_GROUP := &"goal_beacons"
const OBSTACLE_GROUP := &"waypoint_obstacles"
const EXTENT := 52.0
const EDGE_GAP := 4.0
const OBSTACLE_GAP := 4.0
const VISIBLE_INSET := 16.0
const INWARD_STEP := 6.0
const TURN_STEP := deg_to_rad(4.0)
const MAX_TURNS := 24
const PROBE_LENGTH := 0.5
const BADGE_RADIUS := 26.0
const RING_RADIUS := 23.0
const RING_WIDTH := 3.0
const ICON_SIZE := 32.0
const ARROW_START := 30.0
const ARROW_TIP := 50.0
const ARROW_HALF_WIDTH := 17.0
const ARROW_OUTLINE := 5.0
const TEXT_GAP := 30.0
const TEXT_HALF_SIZE := Vector2(20.0, 9.0)
const TEXT_WIDTH := 80.0
const FONT_SIZE := 17
const OUTLINE_SIZE := 7
const BACK_COLOR := Color(0.03, 0.018, 0.01, 0.92)
const TEXT_COLOR := Color(1.0, 0.97, 0.88)

@export var badge: Texture2D

var _waypoints: Array[GoalWaypoint] = []


func _process(_delta: float) -> void:
	_waypoints = _find_waypoints()
	queue_redraw()


func get_waypoints() -> Array[GoalWaypoint]:
	return _waypoints


func _find_waypoints() -> Array[GoalWaypoint]:
	var found: Array[GoalWaypoint] = []
	var camera := get_viewport().get_camera_3d()
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if camera == null or hero == null:
		return found
	var obstacles := _get_obstacles()
	for beacon: GoalBeacon in get_tree().get_nodes_in_group(BEACON_GROUP):
		if beacon.is_queued_for_deletion() or _is_in_sight(camera, beacon, obstacles):
			continue
		var waypoint := _point_to(beacon, camera, hero)
		if waypoint.direction.is_zero_approx():
			continue
		_place(waypoint, camera.unproject_position(hero.global_position), obstacles)
		found.append(waypoint)
		obstacles.append(Rect2(waypoint.center, Vector2.ZERO).grow(EXTENT))
	return found


func _get_obstacles() -> Array[Rect2]:
	var obstacles: Array[Rect2] = []
	for control: Control in get_tree().get_nodes_in_group(OBSTACLE_GROUP):
		if control.is_visible_in_tree():
			obstacles.append(control.get_global_rect().grow(OBSTACLE_GAP))
	return obstacles


func _is_in_sight(camera: Camera3D, beacon: Node3D, obstacles: Array[Rect2]) -> bool:
	if camera.is_position_behind(beacon.global_position):
		return false
	var place := camera.unproject_position(beacon.global_position)
	if not _get_safe_rect().grow(-VISIBLE_INSET).has_point(place):
		return false
	return not obstacles.any(func(obstacle: Rect2) -> bool: return obstacle.has_point(place))


func _get_safe_rect() -> Rect2:
	var insets := SafeArea.get_insets(size)
	return Rect2(Vector2.ZERO, size).grow_individual(-insets.x, -insets.y, -insets.z, -insets.w)


func _point_to(beacon: GoalBeacon, camera: Camera3D, hero: Node3D) -> GoalWaypoint:
	var waypoint := GoalWaypoint.new()
	var offset := beacon.global_position - hero.global_position
	offset.y = 0.0
	var towards_goal := hero.global_position + offset.normalized() * PROBE_LENGTH
	var start := camera.unproject_position(hero.global_position)
	waypoint.direction = start.direction_to(camera.unproject_position(towards_goal))
	waypoint.distance = roundi(offset.length())
	waypoint.icon = beacon.icon
	waypoint.color = beacon.color
	return waypoint


func _place(waypoint: GoalWaypoint, start: Vector2, obstacles: Array[Rect2]) -> void:
	var border := _get_safe_rect().grow(-EXTENT - EDGE_GAP)
	start = start.clamp(border.position, border.end)
	for turn in MAX_TURNS:
		var side := 1.0 if turn % 2 == 0 else -1.0
		var angle := side * ceilf(turn * 0.5) * TURN_STEP
		waypoint.center = _slide_inward(start, waypoint.direction.rotated(angle), border, obstacles)
		if _is_free(waypoint.center, obstacles):
			return


func _slide_inward(
	start: Vector2, direction: Vector2, border: Rect2, obstacles: Array[Rect2]
) -> Vector2:
	var reach := _distance_to_border(start, direction, border)
	var length := reach
	while length > reach * 0.5:
		var center := start + direction * length
		if _is_free(center, obstacles):
			return center
		length -= INWARD_STEP
	return start + direction * reach


func _distance_to_border(start: Vector2, direction: Vector2, border: Rect2) -> float:
	var reach := INF
	for axis in [Vector2.AXIS_X, Vector2.AXIS_Y]:
		if is_zero_approx(direction[axis]):
			continue
		var limit := border.end[axis] if direction[axis] > 0.0 else border.position[axis]
		reach = minf(reach, (limit - start[axis]) / direction[axis])
	return reach


func _is_free(center: Vector2, obstacles: Array[Rect2]) -> bool:
	var area := Rect2(center, Vector2.ZERO).grow(EXTENT)
	return not obstacles.any(func(obstacle: Rect2) -> bool: return obstacle.intersects(area))


func _draw() -> void:
	for waypoint in _waypoints:
		_draw_arrow(waypoint)
		_draw_badge(waypoint)
		_draw_distance(waypoint)


func _draw_arrow(waypoint: GoalWaypoint) -> void:
	var sideways := waypoint.direction.orthogonal() * ARROW_HALF_WIDTH
	var base := waypoint.center + waypoint.direction * ARROW_START
	var tip := waypoint.center + waypoint.direction * ARROW_TIP
	var corners := PackedVector2Array([tip, base + sideways, base - sideways, tip])
	draw_polyline(corners, BACK_COLOR, ARROW_OUTLINE, true)
	draw_colored_polygon(corners.slice(0, 3), waypoint.color)


func _draw_badge(waypoint: GoalWaypoint) -> void:
	var badge_area := Rect2(waypoint.center, Vector2.ZERO).grow(BADGE_RADIUS)
	draw_texture_rect(badge, badge_area, false)
	draw_circle(waypoint.center, RING_RADIUS, waypoint.color, false, RING_WIDTH, true)
	var icon_area := Rect2(waypoint.center, Vector2.ZERO).grow(ICON_SIZE * 0.5)
	draw_texture_rect(waypoint.icon, icon_area, false)


func _draw_distance(waypoint: GoalWaypoint) -> void:
	var font := get_theme_default_font()
	var text := "%d m" % waypoint.distance
	var middle := waypoint.center - waypoint.direction * (TEXT_GAP + TEXT_HALF_SIZE.y)
	middle.x -= waypoint.direction.x * (TEXT_HALF_SIZE.x - TEXT_HALF_SIZE.y)
	var baseline := middle + Vector2(-TEXT_WIDTH * 0.5, FONT_SIZE * 0.35)
	var alignment := HORIZONTAL_ALIGNMENT_CENTER
	draw_string_outline(
		font, baseline, text, alignment, TEXT_WIDTH, FONT_SIZE, OUTLINE_SIZE, BACK_COLOR
	)
	draw_string(font, baseline, text, alignment, TEXT_WIDTH, FONT_SIZE, TEXT_COLOR)
