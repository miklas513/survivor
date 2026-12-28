extends RefCounted
class_name EquipmentForge

var _catalog: EquipmentCatalog


func _init(catalog: EquipmentCatalog) -> void:
	_catalog = catalog


func create_random(difficulty_rank: int) -> EquipmentItem:
	return create(
		_catalog.slots.pick_random(),
		roll_rarity(difficulty_rank),
		_catalog.sets.pick_random(),
	)


func create(
	slot: EquipmentSlotDefinition,
	rarity: EquipmentRarityDefinition,
	set_definition: EquipmentSetDefinition
) -> EquipmentItem:
	var item := EquipmentItem.new()
	item.slot = slot.id
	item.rarity = rarity.id
	item.set_id = set_definition.id
	var candidates := _catalog.stats.duplicate()
	candidates.shuffle()
	for definition: EquipmentStatDefinition in candidates.slice(0, rarity.stat_count):
		var value := randf_range(definition.value_min, definition.value_max) * rarity.value_mult
		item.stats[definition.stat] = maxf(definition.step, snappedf(value, definition.step))
	return item


func roll_rarity(difficulty_rank: int) -> EquipmentRarityDefinition:
	var total := 0.0
	for rarity in _catalog.rarities:
		total += rarity.drop_weights[difficulty_rank]
	var roll := randf() * total
	for rarity in _catalog.rarities:
		roll -= rarity.drop_weights[difficulty_rank]
		if roll <= 0.0:
			return rarity
	return _catalog.rarities[0]
