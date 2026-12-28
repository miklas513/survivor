extends UniqueEffect

const LAUNCH_HEIGHT := 1.1
const RETARGET_DELAY := 0.2

@export var spit_scene: PackedScene
@export var interval: float = 3.5
@export var head_count: int = 3
@export var reach: float = 10.0
@export var damage: float = 10.0
@export var poison_damage_per_second: float = 8.0
@export var poison_duration: float = 3.0
@export var enemies_per_spit: int = 2

var _until_spit: float = 1.0


func _physics_process(delta: float) -> void:
	if not RunManager.run_active:
		return
	_until_spit -= delta
	if _until_spit > 0.0:
		return
	var targets := _find_targets()
	_until_spit = RETARGET_DELAY if targets.is_empty() else interval
	for target in targets:
		_spit_at(target)


func _find_targets() -> Array[Node3D]:
	var enemies := EnemyTargeting.find_in_radius(get_tree(), global_position, reach)
	enemies.sort_custom(_is_nearer)
	return enemies.slice(0, head_count)


func _is_nearer(first: Node3D, second: Node3D) -> bool:
	return (
		global_position.distance_squared_to(first.global_position)
		< global_position.distance_squared_to(second.global_position)
	)


func _spit_at(target: Node3D) -> void:
	var direction := target.global_position - global_position
	direction.y = 0.0
	if direction.is_zero_approx():
		direction = Vector3.FORWARD
	var spit := spit_scene.instantiate() as PiercingProjectile
	spit.damage = _scaled_damage(damage)
	spit.hits_left = enemies_per_spit
	spit.poison_dps = _scaled_damage(poison_damage_per_second) * float(_hero.get("poison_mult"))
	spit.poison_duration = poison_duration
	_get_world().add_child(spit)
	spit.global_position = global_position + Vector3.UP * LAUNCH_HEIGHT
	spit.launch(direction.normalized())
