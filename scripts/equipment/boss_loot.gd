extends Node

signal presented

const BOSS_ROLLS := 2
const LOOT_DROP_SCENE := preload("res://scenes/equipment/loot_drop.tscn")
const DROP_ANGLES: Array[float] = [0.0, 0.9, -0.9]

var _found: Array[EquipmentItem] = []
var _sold: Array[EquipmentItem] = []
var _drops_before_result: int = 0
var _drops_in_the_air: int = 0

@onready var _banner: LootBanner = $LootBanner


func drop_from_miniboss() -> void:
	_drop(1, _find_miniboss())


func drop_from_boss() -> void:
	var boss := _find_boss()
	_drop(BOSS_ROLLS, boss)
	_drop_treasure(boss)


func drop_from_goal(giver: Node3D) -> void:
	_drop(1, giver)


func get_found_items() -> Array[EquipmentItem]:
	return _found


func get_sold_items() -> Array[EquipmentItem]:
	return _sold


func is_presenting() -> bool:
	return _drops_before_result > 0


func _drop(rolls: int, giver: Node3D) -> void:
	var inventory := EquipmentInventory.new()
	var catalog := inventory.catalog
	var best := _roll_best(EquipmentForge.new(catalog), catalog, rolls)
	if not inventory.add(best):
		_sold.append(best)
	_present(best, catalog, giver)


func _drop_treasure(giver: Node3D) -> void:
	var inventory := EquipmentInventory.new()
	if inventory.catalog.get_unique_of_boss(RunManager.map.boss_id) == null:
		return
	var treasure := BossTreasure.roll(inventory, RunManager.map.boss_id, RunManager.difficulty)
	if treasure == null:
		return
	if treasure.is_duplicate:
		_sold.append(treasure.item)
	treasure.hand_over()
	_present(treasure.item, inventory.catalog, giver)


func _present(item: EquipmentItem, catalog: EquipmentCatalog, giver: Node3D) -> void:
	var rarity := catalog.get_rarity(item.rarity)
	_found.append(item)
	var hero := get_tree().get_first_node_in_group("player") as Node3D
	if hero == null:
		_announce(item, catalog)
		return
	var ends_run := giver != null and giver == _find_boss()
	var drop := LOOT_DROP_SCENE.instantiate() as LootDrop
	drop.icon = catalog.get_item_icon(item)
	drop.color = rarity.color
	drop.landed.connect(_announce.bind(item, catalog))
	drop.collected.connect(_on_collected.bind(ends_run))
	if ends_run:
		drop.process_mode = Node.PROCESS_MODE_ALWAYS
		_drops_before_result += 1
	add_child(drop)
	var origin := giver.global_position if giver != null else hero.global_position
	drop.fall(origin, hero, DROP_ANGLES[_drops_in_the_air % DROP_ANGLES.size()])
	_drops_in_the_air += 1


func _find_miniboss() -> Node3D:
	return get_tree().get_first_node_in_group("miniboss") as Node3D


func _find_boss() -> Node3D:
	for boss in get_tree().get_nodes_in_group("boss"):
		if not boss.is_in_group("miniboss"):
			return boss as Node3D
	return null


func _announce(item: EquipmentItem, catalog: EquipmentCatalog) -> void:
	_banner.show_item(item, catalog, item in _sold)


func _on_collected(is_before_result: bool) -> void:
	_drops_in_the_air -= 1
	if not is_before_result:
		return
	_drops_before_result -= 1
	if _drops_before_result == 0:
		presented.emit()


func _roll_best(forge: EquipmentForge, catalog: EquipmentCatalog, rolls: int) -> EquipmentItem:
	var best := forge.create_random(RunManager.difficulty.rank)
	for i in rolls - 1:
		var other := forge.create_random(RunManager.difficulty.rank)
		if catalog.get_rarity(other.rarity).rank > catalog.get_rarity(best.rarity).rank:
			best = other
	return best
