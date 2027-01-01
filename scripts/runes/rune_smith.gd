extends RefCounted
class_name RuneSmith

var inventory: EquipmentInventory
var runes := RuneCatalog.new()

var _discount := City.new().get_smithy_discount()


func _init(used_inventory: EquipmentInventory) -> void:
	inventory = used_inventory


func get_price(rune: RuneDefinition) -> MaterialPrice:
	return rune.get_price().get_reduced(_discount)


func can_craft(rune: RuneDefinition) -> bool:
	return get_price(rune).is_affordable()


func craft(rune: RuneDefinition) -> bool:
	if not can_craft(rune):
		return false
	RunePouch.add(rune.id, 1)
	return get_price(rune).pay()


func get_choices(item: EquipmentItem, socket: int) -> Array[RuneDefinition]:
	return runes.definitions.filter(
		func(rune: RuneDefinition) -> bool: return can_insert(item, rune, socket)
	)


func can_insert(item: EquipmentItem, rune: RuneDefinition, socket: int) -> bool:
	return (
		item in inventory.get_all_items()
		and socket >= 0
		and socket < inventory.catalog.get_socket_count(item)
		and RunePouch.get_amount(rune.id) > 0
		and item.runes.slice(socket, socket + 1) != [rune.id]
		and not _has_kind_elsewhere(item, rune.stat, socket)
	)


func insert(item: EquipmentItem, rune: RuneDefinition, socket: int) -> bool:
	if not can_insert(item, rune, socket) or not RunePouch.take(rune.id):
		return false
	var changed := item.runes.duplicate()
	if socket < changed.size():
		RunePouch.add(changed[socket], 1)
		changed[socket] = rune.id
	else:
		changed.append(rune.id)
	inventory.set_runes(item, changed)
	return true


func remove(item: EquipmentItem, socket: int) -> bool:
	if socket < 0 or socket >= item.runes.size() or item not in inventory.get_all_items():
		return false
	var changed := item.runes.duplicate()
	RunePouch.add(changed[socket], 1)
	changed.remove_at(socket)
	inventory.set_runes(item, changed)
	return true


func _has_kind_elsewhere(item: EquipmentItem, stat: StringName, socket: int) -> bool:
	for index in item.runes.size():
		var rune := runes.get_definition(item.runes[index])
		if index != socket and rune != null and rune.stat == stat:
			return true
	return false
