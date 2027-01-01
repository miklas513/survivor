extends RefCounted
class_name MaterialPrice

var gold: int
var materials: Dictionary[StringName, int]


func _init(price_gold: int, price_materials: Dictionary[StringName, int]) -> void:
	gold = price_gold
	materials = price_materials


func is_affordable() -> bool:
	return SavedMaterials.can_pay(gold, materials)


func pay() -> bool:
	return SavedMaterials.pay(gold, materials)


func get_reduced(discount: float) -> MaterialPrice:
	var reduced: Dictionary[StringName, int] = {}
	for id in materials:
		reduced[id] = _reduce(materials[id], discount)
	return MaterialPrice.new(_reduce(gold, discount), reduced)


func _reduce(amount: int, discount: float) -> int:
	return roundi(amount * (1.0 - discount))
