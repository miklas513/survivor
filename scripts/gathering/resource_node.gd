extends Breakable
class_name ResourceNode


const GROUP_PATTERN := "resource_%s"

@export var yielded: CraftingMaterialDefinition
@export var amount: int = 2
@export var harvest_reach: float = 1.5
@export var seconds_per_hit: float = 0.35

var _until_hit: float = 0.0


func _ready() -> void:
	super()
	add_to_group(_get_resource_group())
	_until_hit = seconds_per_hit


func _physics_process(delta: float) -> void:
	if is_broken() or not _is_hero_close():
		_until_hit = seconds_per_hit
		return
	_until_hit -= delta
	if _until_hit <= 0.0:
		_until_hit = seconds_per_hit
		take_hit()


func smash() -> void:
	var was_broken := is_broken()
	super()
	if not was_broken:
		remove_from_group(_get_resource_group())


func restore() -> void:
	super()
	add_to_group(_get_resource_group())


func _is_hero_close() -> bool:
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	return hero != null and is_near(hero.global_position, harvest_reach)


func _drop_loot() -> void:
	super()
	MaterialPickup.drop(self, yielded, amount)


func _get_resource_group() -> StringName:
	return StringName(GROUP_PATTERN % yielded.id)
