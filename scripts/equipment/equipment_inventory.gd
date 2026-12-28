extends RefCounted
class_name EquipmentInventory

const MAX_ITEMS := 60
const SAVE_KEY := "equipment"
const ITEMS := "items"
const EQUIPPED := "equipped"

var catalog := EquipmentCatalog.new()
var items: Array[EquipmentItem] = []
var equipped: Dictionary[StringName, EquipmentItem] = {}


func _init() -> void:
	var saved: Dictionary = SaveManager.data.get(SAVE_KEY, {})
	for raw: Variant in _list_from(saved, ITEMS):
		var item := _read_item(raw)
		if item != null:
			items.append(item)
	for raw: Variant in _list_from(saved, EQUIPPED):
		var item := _read_item(raw)
		if item != null:
			equipped[item.slot] = item


func add(item: EquipmentItem) -> bool:
	if items.size() >= MAX_ITEMS:
		SaveManager.add_gold(get_price(item))
		return false
	items.append(item)
	_save()
	return true


func equip(item: EquipmentItem) -> void:
	if item not in items:
		push_error("EquipmentInventory: only stored items can be equipped")
		return
	items.erase(item)
	if equipped.has(item.slot):
		items.append(equipped[item.slot])
	equipped[item.slot] = item
	_save()


func unequip(slot: StringName) -> void:
	if not equipped.has(slot):
		return
	items.append(equipped[slot])
	equipped.erase(slot)
	_save()


func sell(item: EquipmentItem) -> void:
	if item not in items:
		push_error("EquipmentInventory: only stored items can be sold")
		return
	items.erase(item)
	_save()
	SaveManager.add_gold(get_price(item))


func get_price(item: EquipmentItem) -> int:
	return catalog.get_rarity(item.rarity).sell_price


func count_pieces(set_id: StringName) -> int:
	return (
		equipped
		. values()
		. filter(func(item: EquipmentItem) -> bool: return item.set_id == set_id)
		. size()
	)


func get_totals() -> Dictionary[StringName, float]:
	var totals: Dictionary[StringName, float] = {}
	for item: EquipmentItem in equipped.values():
		for stat in item.stats:
			totals[stat] = totals.get(stat, 0.0) + item.stats[stat]
	for definition in catalog.sets:
		var pieces := count_pieces(definition.id)
		for bonus in definition.bonuses:
			if pieces >= bonus.pieces:
				totals[bonus.stat] = totals.get(bonus.stat, 0.0) + bonus.value
	return totals


func apply_to(player: Node) -> void:
	var totals := get_totals()
	for stat in totals:
		var receiver: Node = RunManager if catalog.get_stat(stat).applies_to_run else player
		receiver.call("apply_stat_bonus", stat, totals[stat])


func _read_item(raw: Variant) -> EquipmentItem:
	if raw is not Dictionary:
		return null
	var item := EquipmentItem.from_dictionary(raw)
	return item if catalog.is_known(item) else null


func _list_from(saved: Dictionary, key: String) -> Array:
	var list: Variant = saved.get(key)
	return list if list is Array else []


func _save() -> void:
	SaveManager.data[SAVE_KEY] = {
		ITEMS: items.map(_to_dictionary), EQUIPPED: equipped.values().map(_to_dictionary)
	}
	SaveManager.save_game()


func _to_dictionary(item: EquipmentItem) -> Dictionary:
	return item.to_dictionary()
