extends Node

const UPGRADE_DIR := "res://data/upgrades"

var definitions: Array[UpgradeDefinition] = []

var _levels: Dictionary = {}


func _ready() -> void:
	add_to_group("upgrade_system")
	definitions.assign(ResourceDirectory.load_of_type(UPGRADE_DIR, UpgradeDefinition))


func get_offers(count: int = 3) -> Array[UpgradeDefinition]:
	var available: Array[UpgradeDefinition] = []
	for definition in definitions:
		if get_level(definition.id) < definition.max_level:
			available.append(definition)

	available.shuffle()
	return available.slice(0, count)


func get_level(id: StringName) -> int:
	return int(_levels.get(id, 0))


func get_levels() -> Dictionary:
	return _levels.duplicate()


func grant(id: StringName) -> void:
	for definition in definitions:
		if definition.id == id:
			apply(definition)
			return
	push_error("UpgradeSystem: no upgrade called '%s'" % id)


func apply(upgrade: UpgradeDefinition) -> void:
	if upgrade == null:
		return

	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		_improve_weapon(player, upgrade)
		_improve_stat(player, upgrade)
	_levels[upgrade.id] = get_level(upgrade.id) + 1


func _improve_weapon(player: Node, upgrade: UpgradeDefinition) -> void:
	if upgrade.weapon_node_name.is_empty():
		return
	var weapon := player.get_node_or_null(upgrade.weapon_node_name)
	if weapon == null:
		return
	if weapon.has_method("is_unlocked") and not weapon.call("is_unlocked"):
		weapon.call("unlock")
	else:
		weapon.call("upgrade_weapon")


func _improve_stat(player: Node, upgrade: UpgradeDefinition) -> void:
	if not upgrade.stat.is_empty():
		player.call("apply_stat_bonus", upgrade.stat, upgrade.stat_bonus)
