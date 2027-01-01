extends RefCounted
class_name Smithy

const RECIPE_DIR := "res://data/smithy/recipes"
const UPGRADE_PRICE: UpgradePriceDefinition = preload("res://data/smithy/upgrade_price.tres")

var inventory: EquipmentInventory
var recipes: Array[CraftingRecipeDefinition] = []

var _forge: EquipmentForge
var _discount := City.new().get_smithy_discount()


func _init(used_inventory: EquipmentInventory) -> void:
	inventory = used_inventory
	_forge = EquipmentForge.new(inventory.catalog)
	recipes.assign(ResourceDirectory.load_of_type(RECIPE_DIR, CraftingRecipeDefinition))
	recipes.sort_custom(
		func(a: CraftingRecipeDefinition, b: CraftingRecipeDefinition) -> bool:
			return a.sort_order < b.sort_order
	)


func get_upgrade_price(item: EquipmentItem) -> MaterialPrice:
	var rank := inventory.catalog.get_rarity(item.rarity).rank
	return UPGRADE_PRICE.get_price(item.level + 1, rank).get_reduced(_discount)


func can_upgrade(item: EquipmentItem) -> bool:
	return not item.is_fully_upgraded() and get_upgrade_price(item).is_affordable()


func upgrade(item: EquipmentItem) -> bool:
	if item.is_fully_upgraded() or not get_upgrade_price(item).pay():
		return false
	inventory.raise_level(item)
	return true


func get_crafting_price(recipe: CraftingRecipeDefinition) -> MaterialPrice:
	return recipe.get_price().get_reduced(_discount)


func can_craft(recipe: CraftingRecipeDefinition) -> bool:
	return not inventory.is_full() and get_crafting_price(recipe).is_affordable()


func craft(
	recipe: CraftingRecipeDefinition,
	slot: EquipmentSlotDefinition,
	set_definition: EquipmentSetDefinition
) -> EquipmentItem:
	if inventory.is_full() or not get_crafting_price(recipe).pay():
		return null
	var rarity := inventory.catalog.get_rarity(recipe.rarity)
	var item := _forge.create(slot, rarity, set_definition)
	inventory.add(item)
	return item
