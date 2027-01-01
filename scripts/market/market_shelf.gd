extends RefCounted
class_name MarketShelf

const BUNDLE_DIR := "res://data/market/bundles"
const ITEM := "item"
const RUNE := "rune"
const BUNDLE := "bundle"

var bundles: Array[MaterialBundleDefinition] = []

var _definition: MarketDefinition
var _inventory: EquipmentInventory
var _catalog: EquipmentCatalog


func _init(definition: MarketDefinition, inventory: EquipmentInventory) -> void:
	_definition = definition
	_inventory = inventory
	_catalog = inventory.catalog
	bundles.assign(ResourceDirectory.load_of_type(BUNDLE_DIR, MaterialBundleDefinition))


func draw() -> Array[Dictionary]:
	return _draw_gear() + _draw_runes() + _draw_bundles()


func read(raw: Dictionary) -> MarketOffer:
	if raw.get(ITEM) is Dictionary:
		return _read_gear(raw[ITEM])
	if raw.has(RUNE):
		return _read_rune(StringName(str(raw[RUNE])))
	return _read_bundle(StringName(str(raw.get(BUNDLE, ""))))


func _draw_gear() -> Array[Dictionary]:
	var forge := EquipmentForge.new(_catalog)
	var slots := _catalog.slots.duplicate()
	slots.shuffle()
	var drawn: Array[Dictionary] = []
	for slot: EquipmentSlotDefinition in slots.slice(0, _definition.gear_offers):
		var rarity := _catalog.get_rarity(_pick_weighted(_definition.rarity_weights))
		var item := forge.create(slot, rarity, _catalog.sets.pick_random())
		var raw_item := item.to_dictionary()
		raw_item["stats"].sort()
		drawn.append({ITEM: raw_item})
	return drawn


func _draw_runes() -> Array[Dictionary]:
	var drawn: Array[Dictionary] = []
	while drawn.size() < _definition.rune_offers:
		var tier: int = _pick_weighted(_definition.tier_weights)
		var rune: RuneDefinition = _catalog.runes.get_of_tier(tier).pick_random()
		var offer := {RUNE: String(rune.id)}
		if offer not in drawn:
			drawn.append(offer)
	return drawn


func _draw_bundles() -> Array[Dictionary]:
	var choices := bundles.duplicate()
	choices.shuffle()
	var materials: Array[StringName] = []
	var drawn: Array[Dictionary] = []
	for bundle: MaterialBundleDefinition in choices:
		if drawn.size() < _definition.bundle_offers and bundle.material.id not in materials:
			materials.append(bundle.material.id)
			drawn.append({BUNDLE: String(bundle.id)})
	return drawn


func _pick_weighted(weights: Dictionary) -> Variant:
	var total := 0.0
	for weight: float in weights.values():
		total += weight
	var roll := randf() * total
	for choice: Variant in weights:
		roll -= weights[choice]
		if roll <= 0.0:
			return choice
	return weights.keys()[0]


func _read_gear(raw_item: Dictionary) -> MarketOffer:
	var item := EquipmentItem.from_dictionary(raw_item)
	if not _catalog.is_known(item) or not _definition.rarity_prices.has(item.rarity):
		return null
	var rarity := _catalog.get_rarity(item.rarity)
	var offer := MarketOffer.new()
	offer.title = _catalog.get_item_name(item)
	offer.detail = "%s: %s" % [rarity.display_name, _catalog.describe_stats(item)]
	offer.icon = _catalog.get_item_icon(item)
	offer.color = rarity.color
	offer.gold = _definition.rarity_prices[item.rarity]
	offer.item = item
	offer.needs_bag_space = true
	offer.hand_over = _inventory.add.bind(item)
	return offer


func _read_rune(rune_id: StringName) -> MarketOffer:
	var rune := _catalog.runes.get_definition(rune_id)
	if rune == null or not _definition.tier_prices.has(rune.tier):
		return null
	var offer := MarketOffer.new()
	offer.title = rune.display_name
	offer.detail = _catalog.describe_rune(rune)
	offer.icon = rune.icon
	offer.gold = _definition.tier_prices[rune.tier]
	offer.hand_over = _hand_over_rune.bind(rune)
	return offer


func _read_bundle(bundle_id: StringName) -> MarketOffer:
	for bundle in bundles:
		if bundle.id == bundle_id:
			var offer := MarketOffer.new()
			offer.title = bundle.display_name
			offer.detail = "%d %s" % [bundle.amount, bundle.material.display_name]
			offer.icon = bundle.material.icon
			offer.gold = bundle.gold
			offer.hand_over = _hand_over_bundle.bind(bundle)
			return offer
	return null


func _hand_over_rune(rune: RuneDefinition) -> void:
	RunePouch.add(rune.id, 1)
	SaveManager.save_game()


func _hand_over_bundle(bundle: MaterialBundleDefinition) -> void:
	SavedMaterials.stage(bundle.material.id, bundle.amount)
	SaveManager.save_game()
