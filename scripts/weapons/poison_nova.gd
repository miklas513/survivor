extends CooldownWeapon

const CLOUD_INNER_RATIO := 0.3
const CLOUD_DURATION := 0.6
const FULL_CIRCLE := 360.0
const FLOOR_OFFSET := Vector3(0.0, -0.9, 0.0)

@export var cloud_color: Color = Color(0.45, 0.95, 0.25, 0.6)
@export var radius_per_level: float = 0.35
@export var poison_dps_ratio: float = 1.0
@export var poison_duration: float = 3.0


func _attack() -> bool:
	var enemies := EnemyTargeting.find_in_radius(get_tree(), global_position, _radius())
	if enemies.is_empty():
		return false

	for enemy in enemies:
		enemy.call("take_damage", _roll_damage())
		enemy.call("apply_poison", _poison_dps(poison_dps_ratio), poison_duration)
	Breakable.hit_all_near(get_tree(), global_position, _radius())
	_show_cloud()
	return true


func _show_cloud() -> void:
	var cloud := WeaponEffects.sector(CLOUD_INNER_RATIO, FULL_CIRCLE, cloud_color)
	cloud.position = FLOOR_OFFSET
	cloud.scale = Vector3.ONE * _radius()
	cloud.grow_from = 0.2
	cloud.duration = CLOUD_DURATION
	add_child(cloud)


func _radius() -> float:
	return _area(definition.attack_range + _level_bonus(radius_per_level))
