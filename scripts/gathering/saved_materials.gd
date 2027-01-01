extends RefCounted
class_name SavedMaterials

const SAVE_KEY := "materials"


static func get_amount(id: StringName) -> int:
	return int(SaveManager.data.get(SAVE_KEY, {}).get(String(id), 0))


static func stage(id: StringName, amount: int) -> void:
	var amounts: Dictionary = SaveManager.data.get(SAVE_KEY, {}).duplicate()
	amounts[String(id)] = get_amount(id) + amount
	SaveManager.data[SAVE_KEY] = amounts


static func can_pay(gold: int, materials: Dictionary[StringName, int]) -> bool:
	return (
		SaveManager.get_gold() >= gold
		and materials.keys().all(
			func(id: StringName) -> bool: return get_amount(id) >= materials[id]
		)
	)


static func pay(gold: int, materials: Dictionary[StringName, int]) -> bool:
	if not can_pay(gold, materials):
		return false
	SaveManager.stage_spending(gold)
	for id in materials:
		stage(id, -materials[id])
	SaveManager.save_game()
	return true


static func stage_refund(gold: int, materials: Dictionary[StringName, int]) -> void:
	SaveManager.data["gold"] = SaveManager.get_gold() + gold
	for id in materials:
		stage(id, materials[id])
