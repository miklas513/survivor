extends RefCounted
class_name TurretYard

const TURRET_DIR := "res://data/turrets"
const FIRST_LEVEL := 1

var definitions: Array[TurretDefinition] = []


func _init() -> void:
	definitions.assign(ResourceDirectory.load_of_type(TURRET_DIR, TurretDefinition))
	definitions.sort_custom(
		func(a: TurretDefinition, b: TurretDefinition) -> bool: return a.sort_order < b.sort_order
	)


func get_turret(site: StringName) -> TurretDefinition:
	var kind := SavedTurrets.get_kind(site)
	for definition in definitions:
		if definition.id == kind:
			return definition
	return null


func get_level(site: StringName) -> int:
	var turret := get_turret(site)
	return 0 if turret == null else mini(SavedTurrets.get_level(site), turret.max_level)


func is_known(site: StringName) -> bool:
	return SavedTurrets.get_kind(site).is_empty() or get_turret(site) != null


func is_complete(site: StringName, turret: TurretDefinition) -> bool:
	return get_turret(site) == turret and get_level(site) >= turret.max_level


func get_next_level(site: StringName, turret: TurretDefinition) -> int:
	return get_level(site) + 1 if get_turret(site) == turret else FIRST_LEVEL


func get_price(site: StringName, turret: TurretDefinition) -> MaterialPrice:
	return turret.price.get_price(get_next_level(site, turret), 0)


func get_refund(site: StringName, turret: TurretDefinition) -> MaterialPrice:
	var standing := get_turret(site)
	var refund := MaterialPrice.new(0, {})
	if standing == null or standing == turret:
		return refund
	for level in range(FIRST_LEVEL, get_level(site) + 1):
		refund = refund.get_sum(standing.price.get_price(level, 0))
	return refund


func can_build(site: StringName, turret: TurretDefinition) -> bool:
	if not is_known(site) or is_complete(site, turret):
		return false
	return get_price(site, turret).is_affordable_with(get_refund(site, turret))


func build(site: StringName, turret: TurretDefinition) -> bool:
	if not can_build(site, turret):
		return false
	var price := get_price(site, turret)
	var refund := get_refund(site, turret)
	SavedTurrets.stage(site, turret.id, get_next_level(site, turret))
	SavedMaterials.stage_refund(refund.gold, refund.materials)
	return price.pay()
