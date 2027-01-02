extends Node3D
class_name Blast

const STRONG_GROUP := &"boss"
const HEIGHT := Vector3(0.0, 0.5, 0.0)
const LOOK: ShaderMaterial = preload("res://assets/materials/danger_blast.tres")

@export var radius: float = 3.0
@export var enemy_damage_share: float = 0.6
@export var strong_enemy_damage_share: float = 0.02
@export var hero_damage: float = 0.0
@export var color: Color = Color("#ff5a2e")
@export var sound: StringName = &"boss_die"


func explode() -> void:
	for enemy in EnemyTargeting.find_in_radius(get_tree(), global_position, radius):
		enemy.call("take_damage", _damage_to(enemy))
	_hurt_hero()
	Breakable.hit_all_near(get_tree(), global_position, radius)
	AudioManager.play_sfx(sound, -9.0, 0.1)
	_show_blast()


func _show_blast() -> void:
	if color.a > 0.0:
		var effect := WeaponEffects.blast(global_position + HEIGHT, radius, color)
		effect.look = LOOK
		get_tree().root.add_child(effect)


func _damage_to(enemy: Node3D) -> float:
	var is_strong := enemy.is_in_group(STRONG_GROUP)
	var share := strong_enemy_damage_share if is_strong else enemy_damage_share
	return float(enemy.get("max_health")) * share


func _hurt_hero() -> void:
	if hero_damage <= 0.0:
		return
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if hero == null:
		return
	var offset := hero.global_position - global_position
	offset.y = 0.0
	if offset.length() <= radius:
		hero.call("take_damage", hero_damage)
