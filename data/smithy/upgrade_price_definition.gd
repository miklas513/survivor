extends Resource
class_name UpgradePriceDefinition

@export var gold_per_level: int = 0
@export var materials_per_level: Dictionary[StringName, int] = {}
@export var first_levels: Dictionary[StringName, int] = {}
@export var extra_share_per_rank: float = 0.0


func get_price(next_level: int, rarity_rank: int) -> MaterialPrice:
	var share := 1.0 + extra_share_per_rank * rarity_rank
	var materials: Dictionary[StringName, int] = {}
	for id in materials_per_level:
		var steps := next_level - int(first_levels.get(id, 1)) + 1
		if steps > 0:
			materials[id] = roundi(materials_per_level[id] * steps * share)
	return MaterialPrice.new(roundi(gold_per_level * next_level * share), materials)
