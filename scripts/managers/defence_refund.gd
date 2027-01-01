extends RefCounted
class_name DefenceRefund

const TURRETS := "turrets"
const ARMY := "army"
const LEVELS := "city_levels"
const COLLECTIONS := "city_collections"
const BARRACKS := "barracks"
const GOLD := "gold"
const MATERIALS := "materials"
const LEVELS_WITHOUT_LEATHER := 3
const LEATHER := 5
const HIGHEST_LEVEL := 10
const PRICES := {
	"arrow_tower": {GOLD: 40, "wood": 15, "stone": 10, "ore": 5},
	"catapult": {GOLD: 60, "wood": 15, "stone": 20, "ore": 5},
	"frost_tower": {GOLD: 60, "stone": 20, "ore": 10},
	BARRACKS: {GOLD: 150, "wood": 24, "stone": 24, "ore": 12},
}


static func pay_back(saved: Dictionary) -> Dictionary:
	var fields := saved.duplicate(true)
	var turrets: Variant = fields.get(TURRETS)
	if turrets is Dictionary:
		for turret: Variant in turrets.values():
			if turret is Dictionary:
				_refund(fields, str(turret.get("kind")), turret.get("level"))
	var levels: Variant = fields.get(LEVELS)
	if levels is Dictionary and levels.has(BARRACKS):
		_refund(fields, BARRACKS, levels[BARRACKS])
		_refund_leather(fields, levels[BARRACKS])
		levels.erase(BARRACKS)
	if fields.get(COLLECTIONS) is Dictionary:
		fields[COLLECTIONS].erase(BARRACKS)
	fields.erase(TURRETS)
	fields.erase(ARMY)
	return fields


static func _refund(fields: Dictionary, kind: String, level: Variant) -> void:
	if level is not int or not PRICES.has(kind):
		return
	for paid: String in PRICES[kind]:
		_add(fields, paid, PRICES[kind][paid] * _sum_up_to(level))


static func _refund_leather(fields: Dictionary, level: Variant) -> void:
	if level is int:
		_add(fields, "leather", LEATHER * _sum_up_to(level - LEVELS_WITHOUT_LEATHER))


static func _add(fields: Dictionary, paid: String, amount: int) -> void:
	if paid == GOLD:
		fields[GOLD] = _get_count(fields, GOLD) + amount
		return
	if fields.get(MATERIALS) is not Dictionary:
		fields[MATERIALS] = {}
	fields[MATERIALS][paid] = _get_count(fields[MATERIALS], paid) + amount


static func _get_count(counts: Dictionary, key: String) -> int:
	var count: Variant = counts.get(key)
	return count if count is int else 0


static func _sum_up_to(level: int) -> int:
	var steps := clampi(level, 0, HIGHEST_LEVEL)
	return roundi(steps * (steps + 1) / 2.0)
