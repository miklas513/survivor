extends RefCounted
class_name EquipmentCatalog

const SLOT_DIR := "res://data/equipment/slots"
const RARITY_DIR := "res://data/equipment/rarities"
const STAT_DIR := "res://data/equipment/stats"
const SET_DIR := "res://data/equipment/sets"
const NO_BREAK_SPACE := "\u00a0"

var slots: Array[EquipmentSlotDefinition] = []
var rarities: Array[EquipmentRarityDefinition] = []
var stats: Array[EquipmentStatDefinition] = []
var sets: Array[EquipmentSetDefinition] = []


func _init() -> void:
	slots.assign(ResourceDirectory.load_of_type(SLOT_DIR, EquipmentSlotDefinition))
	rarities.assign(ResourceDirectory.load_of_type(RARITY_DIR, EquipmentRarityDefinition))
	stats.assign(ResourceDirectory.load_of_type(STAT_DIR, EquipmentStatDefinition))
	sets.assign(ResourceDirectory.load_of_type(SET_DIR, EquipmentSetDefinition))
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
	return null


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


func is_known(item: EquipmentItem) -> bool:
	return (
		get_slot(item.slot) != null
		and get_rarity(item.rarity) != null
		and get_set(item.set_id) != null
		and item.stats.keys().all(func(stat: StringName) -> bool: return get_stat(stat) != null)
		and item.stats.values().all(is_finite)
	)


func get_item_name(item: EquipmentItem) -> String:
	return "%s %s" % [get_slot(item.slot).display_name, get_set(item.set_id).genitive]


func get_item_icon(item: EquipmentItem) -> Texture2D:
	return get_slot(item.slot).icon


func get_accent_color(item: EquipmentItem) -> Color:
	var definition := get_set(item.set_id)
	return definition.accent_color if definition != null else get_rarity(item.rarity).color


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


func describe_stats(item: EquipmentItem) -> String:
	return describe_values(item.stats)


func describe_values(values: Dictionary[StringName, float]) -> String:
	var lines := PackedStringArray()
	for stat in values:
		lines.append(get_stat(stat).describe(values[stat]).replace(" ", NO_BREAK_SPACE))
	return (NO_BREAK_SPACE + "· ").join(lines)
