extends RefCounted
class_name MaterialExchange

var _loss: int = Market.DEFINITION.exchange_loss


func get_rate(
	given: CraftingMaterialDefinition, wanted: CraftingMaterialDefinition
) -> Vector2i:
	var rate := Vector2i(wanted.trade_value * _loss, given.trade_value)
	return rate / _find_common_divisor(rate.x, rate.y)


func count_possible(
	given: CraftingMaterialDefinition, wanted: CraftingMaterialDefinition
) -> int:
	return floori(float(SavedMaterials.get_amount(given.id)) / get_rate(given, wanted).x)


func trade(
	given: CraftingMaterialDefinition, wanted: CraftingMaterialDefinition, times: int
) -> bool:
	if given == wanted or times <= 0 or times > count_possible(given, wanted):
		return false
	var rate := get_rate(given, wanted)
	SavedMaterials.stage(given.id, -rate.x * times)
	SavedMaterials.stage(wanted.id, rate.y * times)
	SaveManager.save_game()
	return true


func _find_common_divisor(first: int, second: int) -> int:
	return first if second == 0 else _find_common_divisor(second, first % second)
