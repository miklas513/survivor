extends Node

signal ultra_unlocked(ultra: UltraWeaponDefinition)

const UPGRADE_DIR := "res://data/upgrades"
const ULTRA_DIR := "res://data/ultra_weapons"
const SLOTS_PER_CATEGORY := {UpgradeDefinition.WEAPON: 4, UpgradeDefinition.PASSIVE: 4}
const CLOSEST_PAIR_CHANCE := 0.5

var definitions: Array[UpgradeDefinition] = []
var ultras: Array[UltraWeaponDefinition] = []

var _levels: Dictionary = {}


func _ready() -> void:
	add_to_group("upgrade_system")
	definitions.assign(ResourceDirectory.load_of_type(UPGRADE_DIR, UpgradeDefinition))
	ultras.assign(ResourceDirectory.load_of_type(ULTRA_DIR, UltraWeaponDefinition))


func get_offers(count: int = 3, seen: Array[UpgradeDefinition] = []) -> Array[UpgradeDefinition]:
	var available := definitions.filter(can_pick)
	available.shuffle()
	var is_seen := func(definition: UpgradeDefinition) -> bool: return definition in seen
	var is_fresh := func(definition: UpgradeDefinition) -> bool: return definition not in seen
	var fresh := available.filter(is_fresh)
	if randf() < CLOSEST_PAIR_CHANCE:
		_put_closest_pair_first(fresh)
	var ordered := fresh + available.filter(is_seen)
	var offers := ordered.slice(0, count)
	_mix_categories(offers, ordered.slice(count))
	return offers


func _put_closest_pair_first(offers: Array[UpgradeDefinition]) -> void:
	var closest: UpgradeDefinition = null
	for offer in offers:
		if _pair_level(offer) > (0 if closest == null else _pair_level(closest)):
			closest = offer
	if closest != null:
		offers.erase(closest)
		offers.push_front(closest)


func _pair_level(upgrade: UpgradeDefinition) -> int:
	var ultra := get_ultra(upgrade.id)
	if ultra == null:
		return 0
	return get_level(ultra.weapon) + get_level(ultra.passive)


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
	var definition := get_definition(id)
	if definition == null:
		push_error("UpgradeSystem: no upgrade called '%s'" % id)
		return
	apply(definition)


func apply(upgrade: UpgradeDefinition) -> void:
	if upgrade == null:
		return

	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		_improve_weapon(player, upgrade)
		_improve_stat(player, upgrade)
	_levels[upgrade.id] = get_level(upgrade.id) + 1
	GameLog.write("upgrade", {"id": upgrade.id, "level": get_level(upgrade.id)})
	SaveManager.discover(upgrade.id)
	_unlock_ultra(player, upgrade.id)


func get_definition(id: StringName) -> UpgradeDefinition:
	for definition in definitions:
		if definition.id == id:
			return definition
	return null


func get_ultra(upgrade_id: StringName) -> UltraWeaponDefinition:
	for ultra in ultras:
		if upgrade_id in [ultra.weapon, ultra.passive]:
			return ultra
	return null


func is_ultra(weapon_id: StringName) -> bool:
	var ultra := get_ultra(weapon_id)
	return ultra != null and is_maxed(ultra.weapon) and is_maxed(ultra.passive)


func is_maxed(id: StringName) -> bool:
	return get_level(id) >= get_definition(id).max_level


func get_known_ultra(upgrade_id: StringName) -> UltraWeaponDefinition:
	var ultra := get_ultra(upgrade_id)
	return ultra if ultra != null and SaveManager.is_discovered(ultra.id) else null


func describe_ultra(upgrade: UpgradeDefinition) -> String:
	var ultra := get_known_ultra(upgrade.id)
	if ultra == null:
		return ""
	var partner := get_definition(ultra.get_partner(upgrade.id))
	if is_maxed(partner.id) and get_level(upgrade.id) + 1 == upgrade.max_level:
		return "Ultra: %s!" % ultra.display_name
	return "Ultra mit %s" % partner.display_name


func _unlock_ultra(player: Node, upgrade_id: StringName) -> void:
	if player == null or not is_ultra(upgrade_id):
		return
	var ultra := get_ultra(upgrade_id)
	var weapon := player.get_node_or_null(get_definition(ultra.weapon).weapon_node_name)
	if weapon == null:
		return
	weapon.call("evolve", ultra)
	SaveManager.discover(ultra.id)
	GameLog.write("ultra weapon", {"id": ultra.id})
	ultra_unlocked.emit(ultra)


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
	if upgrade.stat.is_empty():
		return
	var receiver: Node = RunManager if upgrade.applies_to_run else player
	receiver.call("apply_stat_bonus", upgrade.stat, upgrade.stat_bonus)
