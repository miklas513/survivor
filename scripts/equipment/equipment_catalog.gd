extends RefCounted
class_name EquipmentCatalog

const SLOT_DIR := "res://data/equipment/slots"
const RARITY_DIR := "res://data/equipment/rarities"
const STAT_DIR := "res://data/equipment/stats"
const SET_DIR := "res://data/equipment/sets"
const UNIQUE_DIR := "res://data/equipment/uniques"
const UNIQUE_RARITY := preload("res://data/equipment/unique_rarity.tres")
const NO_BREAK_SPACE := "\u00a0"

static var _shared_uniques: Array[UniqueItemDefinition] = []

var slots: Array[EquipmentSlotDefinition] = []
var rarities: Array[EquipmentRarityDefinition] = []
var stats: Array[EquipmentStatDefinition] = []
var sets: Array[EquipmentSetDefinition] = []
var uniques: Array[UniqueItemDefinition] = []
var runes := RuneCatalog.new()


func _init() -> void:
	slots.assign(ResourceDirectory.load_of_type(SLOT_DIR, EquipmentSlotDefinition))
	rarities.assign(ResourceDirectory.load_of_type(RARITY_DIR, EquipmentRarityDefinition))
	stats.assign(ResourceDirectory.load_of_type(STAT_DIR, EquipmentStatDefinition))
	sets.assign(ResourceDirectory.load_of_type(SET_DIR, EquipmentSetDefinition))
	uniques = _get_shared_uniques()
	slots.sort_custom(
		func(a: EquipmentSlotDefinition, b: EquipmentSlotDefinition) -> bool:
			return a.sort_order < b.sort_order
	)
	rarities.sort_custom(
		func(a: EquipmentRarityDefinition, b: EquipmentRarityDefinition) -> bool:
			return a.rank < b.rank
	)


func get_slot(id: StringName) -> EquipmentSlotDefinition:
	for slot in slots:
		if slot.id == id:
			return slot
	return null


func get_rarity(id: StringName) -> EquipmentRarityDefinition:
	for rarity in rarities:
		if rarity.id == id:
			return rarity
	return UNIQUE_RARITY if id == UNIQUE_RARITY.id else null


func get_stat(stat: StringName) -> EquipmentStatDefinition:
	for definition in stats:
		if definition.stat == stat:
			return definition
	return null


func get_set(id: StringName) -> EquipmentSetDefinition:
	for definition in sets:
		if definition.id == id:
			return definition
	return null


func get_unique(id: StringName) -> UniqueItemDefinition:
	for definition in uniques:
		if definition.id == id:
			return definition
	return null


func get_unique_of_boss(boss_id: StringName) -> UniqueItemDefinition:
	for definition in uniques:
		if definition.boss_id == boss_id:
			return definition
	return null


func is_known(item: EquipmentItem) -> bool:
	if item.is_unique():
		return get_unique(item.unique_id) != null
	return (
		get_slot(item.slot) != null
		and get_rarity(item.rarity) in rarities
		and get_set(item.set_id) != null
		and item.stats.keys().all(func(stat: StringName) -> bool: return get_stat(stat) != null)
		and item.stats.values().all(is_finite)
	)


func get_item_name(item: EquipmentItem) -> String:
	var item_name := _get_base_name(item)
	return "%s +%d" % [item_name, item.level] if item.level > 0 else item_name


func _get_base_name(item: EquipmentItem) -> String:
	if item.is_unique():
		return get_unique(item.unique_id).display_name
	return "%s %s" % [get_slot(item.slot).display_name, get_set(item.set_id).genitive]


func get_item_icon(item: EquipmentItem) -> Texture2D:
	if item.is_unique():
		return get_unique(item.unique_id).icon
	return get_slot(item.slot).icon


func get_accent_color(item: EquipmentItem) -> Color:
	if item.is_unique():
		return get_unique(item.unique_id).accent_color
	var definition := get_set(item.set_id)
	return definition.accent_color if definition != null else get_rarity(item.rarity).color


func get_socket_count(item: EquipmentItem) -> int:
	return get_rarity(item.rarity).rune_sockets


func get_active_runes(item: EquipmentItem) -> Array[RuneDefinition]:
	var active: Array[RuneDefinition] = []
	var kinds: Array[StringName] = []
	for id in item.runes.slice(0, get_socket_count(item)):
		var rune := runes.get_definition(id)
		if rune != null and rune.stat not in kinds:
			kinds.append(rune.stat)
			active.append(rune)
	return active


func get_values(item: EquipmentItem) -> Dictionary[StringName, float]:
	var values := item.stats.duplicate()
	for rune in get_active_runes(item):
		values[rune.stat] = values.get(rune.stat, 0.0) + rune.value
	return values


func describe_rune(rune: RuneDefinition) -> String:
	return get_stat(rune.stat).describe(rune.value)


func rate(values: Dictionary[StringName, float]) -> float:
	var rating := 0.0
	for stat in values:
		rating += values[stat] / get_stat(stat).value_max
	return rating


func get_best_stats(item: EquipmentItem, count: int) -> Dictionary[StringName, float]:
	var order := item.stats.keys()
	order.sort_custom(
		func(first: StringName, second: StringName) -> bool:
			return (
				item.stats[first] / get_stat(first).value_max
				> item.stats[second] / get_stat(second).value_max
			)
	)
	var best: Dictionary[StringName, float] = {}
	for stat: StringName in order.slice(0, count):
		best[stat] = item.stats[stat]
	return best


func describe_loot(item: EquipmentItem, stat_count: int) -> String:
	if item.is_unique():
		return get_unique(item.unique_id).effect_text
	return describe_values(get_best_stats(item, stat_count))


func describe_sale(item: EquipmentItem) -> String:
	var reason := "Hast du schon" if item.is_unique() else "Inventar voll"
	return "%s: für %d Gold verkauft." % [reason, get_rarity(item.rarity).sell_price]


func describe_stats(item: EquipmentItem) -> String:
	return describe_values(item.stats)


func describe_values(values: Dictionary[StringName, float]) -> String:
	var lines := PackedStringArray()
	for stat in values:
		lines.append(get_stat(stat).describe(values[stat]).replace(" ", NO_BREAK_SPACE))
	return (NO_BREAK_SPACE + "· ").join(lines)


static func _get_shared_uniques() -> Array[UniqueItemDefinition]:
	if _shared_uniques.is_empty():
		_shared_uniques.assign(ResourceDirectory.load_of_type(UNIQUE_DIR, UniqueItemDefinition))
		_shared_uniques.sort_custom(
			func(a: UniqueItemDefinition, b: UniqueItemDefinition) -> bool:
				return a.sort_order < b.sort_order
		)
	return _shared_uniques
