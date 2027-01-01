extends RefCounted
class_name EquipmentInventory

const MAX_ITEMS := 60
const SAVE_KEY := "equipment"
const ITEMS := "items"
const LOADOUTS := "loadouts"
const NO_ID := 0
const MIN_SET_PIECES := 2

static var _hero_ids: Array[StringName] = []

var catalog := EquipmentCatalog.new()
var items: Array[EquipmentItem] = []
var _loadouts: Dictionary[StringName, Dictionary] = {}
var _unknown_items: Array[Dictionary] = []
var _unknown_loadouts: Dictionary[String, Array] = {}


func _init() -> void:
	var saved: Dictionary = SaveManager.data.get(SAVE_KEY, {})
	_read_items(saved.get(ITEMS))
	_read_loadouts(saved.get(LOADOUTS))
	_assign_missing_ids()


func add(item: EquipmentItem) -> bool:
	if is_full() and not item.is_unique():
		_return_runes(item)
		SaveManager.add_gold(get_price(item))
		return false
	item.id = _next_id()
	item.is_new = true
	items.append(item)
	_save()
	if item.is_unique():
		SaveManager.discover(item.unique_id)
	SaveManager.equipment_item_added.emit(item)
	return true


func equip(hero_id: StringName, item: EquipmentItem) -> void:
	if not can_wear(hero_id):
		push_error("EquipmentInventory: %s cannot wear equipment" % hero_id)
		return
	var wearer := get_wearer(item)
	if wearer == hero_id:
		return
	if wearer != &"":
		_take_off(wearer, item.slot)
	if item not in items:
		push_error("EquipmentInventory: only stored items can be equipped")
		return
	_take_off(hero_id, item.slot)
	_put_on(hero_id, item)
	_save()


func unequip(hero_id: StringName, slot: StringName) -> void:
	if not get_worn(hero_id).has(slot):
		return
	_take_off(hero_id, slot)
	_save()


func sell(item: EquipmentItem) -> void:
	if item not in items:
		push_error("EquipmentInventory: only stored items can be sold")
		return
	items.erase(item)
	_return_runes(item)
	_save()
	SaveManager.add_gold(get_price(item))


func is_full() -> bool:
	return items.size() >= MAX_ITEMS


func raise_level(item: EquipmentItem) -> void:
	item.raise_level()
	_save()


func set_runes(item: EquipmentItem, runes: Array[StringName]) -> void:
	item.runes = runes
	_save()


func can_wear(hero_id: StringName) -> bool:
	return hero_id in _get_hero_ids() and SaveManager.is_character_unlocked(hero_id)


func get_worn(hero_id: StringName) -> Dictionary[StringName, EquipmentItem]:
	var worn: Dictionary[StringName, EquipmentItem] = {}
	worn.assign(_loadouts.get(hero_id, {}))
	return worn


func get_wearer(item: EquipmentItem) -> StringName:
	for hero_id in _loadouts:
		if _loadouts[hero_id].get(item.slot) == item:
			return hero_id
	return &""


func get_items_of_others(hero_id: StringName) -> Array[EquipmentItem]:
	var worn: Array[EquipmentItem] = []
	for wearer in _loadouts:
		if wearer != hero_id:
			worn.append_array(get_worn(wearer).values())
	return worn


func get_all_items() -> Array[EquipmentItem]:
	return items + get_items_of_others(&"")


func get_sorted_items() -> Array[EquipmentItem]:
	var sorted := get_all_items()
	sorted.sort_custom(_is_listed_first)
	return sorted


func owns_unique(unique_id: StringName) -> bool:
	return get_all_items().any(
		func(item: EquipmentItem) -> bool: return item.unique_id == unique_id
	)


func has_found_unique(unique_id: StringName) -> bool:
	return SaveManager.is_discovered(unique_id) or owns_unique(unique_id)


func get_new_items() -> Array[EquipmentItem]:
	return items.filter(func(item: EquipmentItem) -> bool: return item.is_new)


func mark_all_seen() -> void:
	var unseen := get_new_items()
	if unseen.is_empty():
		return
	for item in unseen:
		item.is_new = false
	_save()


func get_price(item: EquipmentItem) -> int:
	return catalog.get_rarity(item.rarity).sell_price


func count_pieces(hero_id: StringName, set_id: StringName) -> int:
	return (
		get_worn(hero_id)
		. values()
		. filter(func(item: EquipmentItem) -> bool: return item.set_id == set_id)
		. size()
	)


func get_totals(hero_id: StringName) -> Dictionary[StringName, float]:
	return sum_up(get_worn(hero_id))


func sum_up(worn: Dictionary[StringName, EquipmentItem]) -> Dictionary[StringName, float]:
	var totals: Dictionary[StringName, float] = {}
	var pieces: Dictionary[StringName, int] = {}
	for item: EquipmentItem in worn.values():
		pieces[item.set_id] = pieces.get(item.set_id, 0) + 1
		var values := catalog.get_values(item)
		for stat in values:
			totals[stat] = totals.get(stat, 0.0) + values[stat]
	for definition in catalog.sets:
		for bonus in definition.bonuses:
			if pieces.get(definition.id, 0) >= bonus.pieces:
				totals[bonus.stat] = totals.get(bonus.stat, 0.0) + bonus.value
	return totals


func describe_gear(hero_id: StringName) -> String:
	var parts := PackedStringArray()
	parts.append("Ausrüstung: %d/%d" % [get_worn(hero_id).size(), catalog.slots.size()])
	for definition in catalog.sets:
		var pieces := count_pieces(hero_id, definition.id)
		if pieces >= MIN_SET_PIECES:
			parts.append("%d× %s" % [pieces, definition.display_name])
	return " · ".join(parts)


func apply_to(player: Node, hero_id: StringName) -> void:
	var totals := get_totals(hero_id)
	for stat in totals:
		var receiver: Node = RunManager if catalog.get_stat(stat).applies_to_run else player
		receiver.call("apply_stat_bonus", stat, totals[stat])
	_add_unique_effects(player, hero_id)


func _add_unique_effects(player: Node, hero_id: StringName) -> void:
	for item: EquipmentItem in get_worn(hero_id).values():
		if item.is_unique():
			player.add_child(catalog.get_unique(item.unique_id).effect_scene.instantiate())


func _is_listed_first(first: EquipmentItem, second: EquipmentItem) -> bool:
	var is_first_worn := get_wearer(first) != &""
	if is_first_worn != (get_wearer(second) != &""):
		return is_first_worn
	var first_rank := catalog.get_rarity(first.rarity).rank
	var second_rank := catalog.get_rarity(second.rarity).rank
	return first.id < second.id if first_rank == second_rank else first_rank > second_rank


func _return_runes(item: EquipmentItem) -> void:
	for rune_id in item.runes:
		RunePouch.add(rune_id, 1)
	item.runes = []


static func _get_hero_ids() -> Array[StringName]:
	if _hero_ids.is_empty():
		for definition in CharacterCatalog.new().get_definitions():
			_hero_ids.append(definition.id)
	return _hero_ids


func _put_on(hero_id: StringName, item: EquipmentItem) -> void:
	items.erase(item)
	_loadouts.get_or_add(hero_id, {})[item.slot] = item


func _take_off(hero_id: StringName, slot: StringName) -> void:
	var worn: Dictionary = _loadouts.get(hero_id, {})
	if worn.has(slot):
		items.append(worn[slot])
		worn.erase(slot)


func _read_items(raw_items: Variant) -> void:
	if raw_items is not Array:
		return
	var used_ids := {}
	for raw: Variant in raw_items:
		if raw is not Dictionary:
			continue
		var item := _read_item(raw)
		if item == null:
			_unknown_items.append(raw)
			continue
		if item.id <= NO_ID or used_ids.has(item.id):
			item.id = NO_ID
		used_ids[item.id] = true
		items.append(item)


func _assign_missing_ids() -> void:
	for item in items:
		if item.id == NO_ID:
			item.id = _next_id()


func _read_item(raw: Dictionary) -> EquipmentItem:
	var item := EquipmentItem.from_dictionary(raw)
	if not catalog.is_known(item):
		return null
	if item.is_unique():
		catalog.get_unique(item.unique_id).restore(item)
	return item


func _read_loadouts(raw_loadouts: Variant) -> void:
	if raw_loadouts is not Dictionary:
		return
	for raw_hero: Variant in raw_loadouts:
		if raw_loadouts[raw_hero] is not Array:
			continue
		var hero_id := StringName(str(raw_hero))
		var ids: Array = raw_loadouts[raw_hero]
		if can_wear(hero_id):
			_read_loadout(hero_id, ids)
			_unknown_loadouts[String(hero_id)] = ids.filter(_is_unknown_item)
		elif hero_id not in _get_hero_ids():
			_unknown_loadouts[String(hero_id)] = ids


func _read_loadout(hero_id: StringName, raw_ids: Array) -> void:
	for raw_id: Variant in raw_ids:
		var item := _find_in_bag(raw_id)
		if item != null and not get_worn(hero_id).has(item.slot):
			_put_on(hero_id, item)


func _find_in_bag(raw_id: Variant) -> EquipmentItem:
	if raw_id is not int or raw_id == NO_ID:
		return null
	for item in items:
		if item.id == raw_id:
			return item
	return null


func _next_id() -> int:
	var highest := 0
	for item in get_all_items():
		highest = maxi(highest, item.id)
	for id: int in _get_unknown_ids():
		highest = maxi(highest, id)
	return highest + 1


func _save() -> void:
	SaveManager.data[SAVE_KEY] = {
		ITEMS: get_all_items().map(_to_dictionary) + _unknown_items,
		LOADOUTS: _get_raw_loadouts(),
	}
	SaveManager.save_game()


func _get_raw_loadouts() -> Dictionary:
	var raw_loadouts := {}
	for hero_id in _loadouts:
		_append_ids(raw_loadouts, String(hero_id), get_worn(hero_id).values().map(_get_id))
	var free_ids := items.map(_get_id) + _get_unknown_ids()
	for hero in _unknown_loadouts:
		var ids := _unknown_loadouts[hero].filter(func(id: Variant) -> bool: return id in free_ids)
		_append_ids(raw_loadouts, hero, ids)
	return raw_loadouts


func _append_ids(raw_loadouts: Dictionary, hero: String, ids: Array) -> void:
	if not ids.is_empty():
		raw_loadouts[hero] = raw_loadouts.get(hero, []) + ids


func _get_unknown_ids() -> Array:
	var ids := _unknown_items.map(func(raw: Dictionary) -> Variant: return raw.get("id"))
	return ids.filter(func(id: Variant) -> bool: return id is int)


func _is_unknown_item(id: Variant) -> bool:
	return id in _get_unknown_ids()


func _get_id(item: EquipmentItem) -> int:
	return item.id


func _to_dictionary(item: EquipmentItem) -> Dictionary:
	return item.to_dictionary()
