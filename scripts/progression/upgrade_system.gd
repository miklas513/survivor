extends Node

const UPGRADE_DIR := "res://data/upgrades"
const SLOTS_PER_CATEGORY := {UpgradeDefinition.WEAPON: 4, UpgradeDefinition.PASSIVE: 4}

var definitions: Array[UpgradeDefinition] = []

var _levels: Dictionary = {}


func _ready() -> void:
	add_to_group("upgrade_system")
	definitions.assign(ResourceDirectory.load_of_type(UPGRADE_DIR, UpgradeDefinition))


func get_offers(count: int = 3, seen: Array[UpgradeDefinition] = []) -> Array[UpgradeDefinition]:
	var available := definitions.filter(can_pick)
	available.shuffle()
	var is_seen := func(definition: UpgradeDefinition) -> bool: return definition in seen
	var is_fresh := func(definition: UpgradeDefinition) -> bool: return definition not in seen
	var ordered := available.filter(is_fresh) + available.filter(is_seen)
	var offers := ordered.slice(0, count)
	_mix_categories(offers, ordered.slice(count))
	return offers


func can_pick(definition: UpgradeDefinition) -> bool:
	if get_level(definition.id) > 0:
		return get_level(definition.id) < definition.max_level
	return get_used_slots(definition.category) < get_slot_limit(definition.category)


func get_slot_limit(category: String) -> int:
	return SLOTS_PER_CATEGORY.get(category, 0)


func get_used_slots(category: String) -> int:
	return _picked_in(category).size()


func get_remaining_picks() -> int:
	var remaining := 0
	for category: String in SLOTS_PER_CATEGORY:
		var free_slots := get_slot_limit(category) - get_used_slots(category)
		remaining += maxi(0, free_slots) * UpgradeDefinition.DEFAULT_MAX_LEVEL
		for definition in _picked_in(category):
			remaining += definition.max_level - get_level(definition.id)
	return remaining


func _picked_in(category: String) -> Array[UpgradeDefinition]:
	return definitions.filter(
		func(definition: UpgradeDefinition) -> bool:
			return definition.category == category and get_level(definition.id) > 0
	)


func _mix_categories(
	offers: Array[UpgradeDefinition], alternatives: Array[UpgradeDefinition]
) -> void:
	if offers.size() < 2:
		return
	var category := offers[0].category
	var is_other := func(offer: UpgradeDefinition) -> bool: return offer.category != category
	if offers.any(is_other):
		return
	var others := alternatives.filter(is_other)
	if not others.is_empty():
		offers[-1] = others[0]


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
