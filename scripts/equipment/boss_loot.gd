extends Node

const BOSS_ROLLS := 2

var _dropped_names := PackedStringArray()


func drop_from_miniboss() -> void:
	_drop(1)


func drop_from_boss() -> void:
	_drop(BOSS_ROLLS)


func drop_from_goal(origin: String) -> void:
	_drop(1, origin + ": ")


func get_dropped_names() -> PackedStringArray:
	return _dropped_names


func _drop(rolls: int, text_start := "") -> void:
	var inventory := EquipmentInventory.new()
	var catalog := inventory.catalog
	var best := _roll_best(EquipmentForge.new(catalog), catalog, rolls)
	var rarity := catalog.get_rarity(best.rarity)
	var item_name := "%s (%s)" % [catalog.get_item_name(best), rarity.display_name]
	var text := catalog.describe_stats(best)
	if not inventory.add(best):
		text = "Inventar voll: für %d Gold verkauft." % rarity.sell_price
	_dropped_names.append(item_name)
	get_tree().call_group(
		"announcements",
		"announce",
		catalog.get_slot(best.slot).icon,
		item_name,
		text_start + text
	)


func _roll_best(forge: EquipmentForge, catalog: EquipmentCatalog, rolls: int) -> EquipmentItem:
	var best := forge.create_random(RunManager.difficulty.rank)
	for i in rolls - 1:
		var other := forge.create_random(RunManager.difficulty.rank)
		if catalog.get_rarity(other.rarity).rank > catalog.get_rarity(best.rarity).rank:
			best = other
	return best
