extends RefCounted
class_name EquipmentMigration

const ITEMS := "items"
const LOADOUTS := "loadouts"
const ITEM_ID := "id"
const SHARED_LOADOUT := "equipped"


static func upgrade(saved: Dictionary, selected_hero: String) -> Dictionary:
	if not saved.has(SHARED_LOADOUT):
		return saved
	var upgraded := saved.duplicate(true)
	upgraded.erase(SHARED_LOADOUT)
	var worn: Variant = saved[SHARED_LOADOUT]
	if worn is Array and not worn.is_empty():
		_hand_over(upgraded, worn, selected_hero)
	return upgraded


static func _hand_over(upgraded: Dictionary, worn: Array, hero: String) -> void:
	var items := _list_from(upgraded, ITEMS)
	var loadouts: Dictionary = {}
	if upgraded.get(LOADOUTS) is Dictionary:
		loadouts = upgraded[LOADOUTS]
	var ids := _list_from(loadouts, hero)
	var next_id := _highest_id(items, loadouts) + 1
	for raw: Variant in worn:
		if raw is not Dictionary:
			continue
		var item: Dictionary = raw.duplicate(true)
		item[ITEM_ID] = next_id
		items.append(item)
		ids.append(next_id)
		next_id += 1
	loadouts[hero] = ids
	upgraded[ITEMS] = items
	upgraded[LOADOUTS] = loadouts


static func _highest_id(items: Array, loadouts: Dictionary) -> int:
	var highest := 0
	for raw: Variant in items:
		if raw is Dictionary and raw.get(ITEM_ID) is int:
			highest = maxi(highest, raw[ITEM_ID])
	for ids: Variant in loadouts.values():
		for id: Variant in ids if ids is Array else []:
			if id is int:
				highest = maxi(highest, id)
	return highest


static func _list_from(source: Dictionary, key: String) -> Array:
	var list: Variant = source.get(key)
	return list if list is Array else []
