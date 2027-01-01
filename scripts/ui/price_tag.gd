extends HFlowContainer
class_name PriceTag

const COIN: Texture2D = preload("res://assets/icons/coin.webp")
const GAP := 10


func _init(price: MaterialPrice, materials: MaterialCatalog) -> void:
	add_theme_constant_override("h_separation", GAP)
	for definition in materials.definitions:
		if price.materials.has(definition.id):
			var owned := SavedMaterials.get_amount(definition.id)
			_add_part(definition.icon, price.materials[definition.id], owned)
	_add_part(COIN, price.gold, SaveManager.get_gold())


func _add_part(icon: Texture2D, needed: int, owned: int) -> void:
	var color := CardBuilder.VALUE_COLOR if owned >= needed else ItemComparison.WORSE_COLOR
	add_child(MaterialAmount.new(icon, str(needed), color))
