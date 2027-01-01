extends RefCounted
class_name EquipmentAdvisor

const NOTICEABLE := 0.01
const EMPTY_PLAN := {"picks": {}, "pieces": {}, "rating": 0.0}

var _inventory: EquipmentInventory
var _catalog: EquipmentCatalog


func _init(inventory: EquipmentInventory) -> void:
	_inventory = inventory
	_catalog = inventory.catalog


func get_changes(hero_id: StringName, item: EquipmentItem) -> Dictionary[StringName, float]:
	var worn := _inventory.get_worn(hero_id)
	var before := _inventory.sum_up(worn)
	worn[item.slot] = item
	var after := _inventory.sum_up(worn)
	var changes: Dictionary[StringName, float] = {}
	for definition in _catalog.stats:
		var change: float = after.get(definition.stat, 0.0) - before.get(definition.stat, 0.0)
		if definition.is_noticeable(change):
			changes[definition.stat] = change
	return changes


func get_gain(hero_id: StringName, item: EquipmentItem) -> float:
	return _catalog.rate(get_changes(hero_id, item))


func is_improvement(hero_id: StringName, item: EquipmentItem) -> bool:
	return get_gain(hero_id, item) > NOTICEABLE


func find_best(hero_id: StringName) -> Dictionary[StringName, EquipmentItem]:
	var current := _inventory.get_worn(hero_id)
	var best := current
	var best_rating := _catalog.rate(_inventory.sum_up(current)) + NOTICEABLE
	for plan: Dictionary in _collect_plans(current):
		var picks: Dictionary[StringName, EquipmentItem] = {}
		picks.assign(plan.picks)
		var rating := _catalog.rate(_inventory.sum_up(picks))
		if rating > best_rating:
			best = picks
			best_rating = rating
	return best


func has_better(hero_id: StringName) -> bool:
	return find_best(hero_id) != _inventory.get_worn(hero_id)


func wear_best(hero_id: StringName) -> void:
	for item: EquipmentItem in find_best(hero_id).values():
		_inventory.equip(hero_id, item)


func _collect_plans(current: Dictionary[StringName, EquipmentItem]) -> Array:
	var plans := {"": EMPTY_PLAN}
	for slot in _catalog.slots:
		var candidates := _find_best_per_set(slot.id, current.get(slot.id))
		if not candidates.is_empty():
			plans = _extend_plans(plans, candidates)
	return plans.values()


func _find_best_per_set(slot: StringName, worn: EquipmentItem) -> Array:
	var best := {}
	if worn != null and worn.is_unique():
		return [worn]
	if worn != null:
		best[worn.set_id] = worn
	for item in _inventory.items:
		if item.slot != slot:
			continue
		var rival: EquipmentItem = best.get(item.set_id)
		if rival == null or _rate(item) > _rate(rival):
			best[item.set_id] = item
	return best.values()


func _extend_plans(plans: Dictionary, candidates: Array) -> Dictionary:
	var extended := {}
	for plan: Dictionary in plans.values():
		for item: EquipmentItem in candidates:
			var next := _add_to_plan(plan, item)
			var key := _describe_pieces(next.pieces)
			if not extended.has(key) or next.rating > extended[key].rating:
				extended[key] = next
	return extended


func _add_to_plan(plan: Dictionary, item: EquipmentItem) -> Dictionary:
	var next := plan.duplicate(true)
	next.picks[item.slot] = item
	next.pieces[item.set_id] = next.pieces.get(item.set_id, 0) + 1
	next.rating += _rate(item)
	return next


func _rate(item: EquipmentItem) -> float:
	return _catalog.rate(_catalog.get_values(item))


func _describe_pieces(pieces: Dictionary) -> String:
	var parts := PackedStringArray()
	for definition in _catalog.sets:
		parts.append(str(pieces.get(definition.id, 0)))
	return ",".join(parts)
