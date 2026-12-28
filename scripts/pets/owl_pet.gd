extends Pet

const MARK_LIFT := 0.09
const MARK_TURNS_PER_SECOND := 0.35
const MARK_MARGIN := 0.35

var _until_mark: float = 0.0
var _target: Node3D = null

@onready var _mark: Node3D = $Mark


func _act(delta: float) -> void:
	_follow_hero(delta)
	_until_mark -= delta
	if _until_mark <= 0.0:
		_mark_most_dangerous()
	_show_mark(delta)


func _mark_most_dangerous() -> void:
	_target = _find_most_dangerous()
	if _target == null:
		return
	_until_mark = definition.get_interval(level)
	_mark.scale = Vector3.ONE * _half_width(_target)
	_target.call("expose", definition.get_power(level), definition.get_interval(level))


func _find_most_dangerous() -> Node3D:
	var most_dangerous: Node3D = null
	var greatest_danger := 0.0
	var reach := definition.get_reach(level)
	for enemy in EnemyTargeting.find_in_radius(get_tree(), hero.global_position, reach):
		if not enemy.has_method("expose"):
			continue
		var danger := float(enemy.get("health")) * float(enemy.get("contact_damage"))
		if danger > greatest_danger:
			greatest_danger = danger
			most_dangerous = enemy
	return most_dangerous


func _show_mark(delta: float) -> void:
	_mark.visible = EnemyTargeting.is_alive(_target)
	if not _mark.visible:
		_until_mark = minf(_until_mark, 0.0)
		return
	_mark.global_position = _target.global_position + Vector3.UP * MARK_LIFT
	_mark.rotate_y(TAU * MARK_TURNS_PER_SECOND * delta)


func _half_width(enemy: Node3D) -> float:
	var body := enemy.get_node_or_null("Body") as MeshInstance3D
	if body == null:
		return 1.0
	return body.get_aabb().size.x * 0.5 + MARK_MARGIN
