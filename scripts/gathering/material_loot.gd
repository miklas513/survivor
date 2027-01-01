extends Node
class_name MaterialLoot

const GROUP := &"material_loot"
const DEFINITION: MaterialLootDefinition = preload("res://data/loot/material_loot.tres")
const MINIBOSS_GROUP := &"miniboss"
const UNITS_PER_PICKUP := 2
const SCATTER := 1.2

var _materials := MaterialCatalog.new()


func _ready() -> void:
	add_to_group(GROUP)


func drop_from(enemy: Node3D, is_elite: bool) -> void:
	if enemy.is_in_group(MINIBOSS_GROUP):
		_scatter(enemy, DEFINITION.miniboss_amount)
	elif is_elite:
		_scatter(enemy, DEFINITION.elite_amount)
	elif randf() < DEFINITION.chance:
		_scatter(enemy, DEFINITION.amount)


static func draw(units: int, weights: Dictionary[StringName, float]) -> Dictionary[StringName, int]:
	var drawn: Dictionary[StringName, int] = {}
	if weights.is_empty():
		return drawn
	for unit in units:
		var id := _pick(weights)
		drawn[id] = drawn.get(id, 0) + 1
	return drawn


func _scatter(enemy: Node3D, units: int) -> void:
	var weights := RunManager.map.material_weights
	if weights.is_empty():
		return
	var pickups := ceili(float(units) / UNITS_PER_PICKUP)
	for number in pickups:
		var offset := Vector3.ZERO
		if pickups > 1:
			offset = Vector3.RIGHT.rotated(Vector3.UP, TAU * number / pickups) * SCATTER
		var material := _materials.get_definition(_pick(weights))
		MaterialPickup.drop(enemy, offset, material, UNITS_PER_PICKUP)


static func _pick(weights: Dictionary[StringName, float]) -> StringName:
	var total := 0.0
	for weight: float in weights.values():
		total += weight
	var roll := randf() * total
	for id in weights:
		roll -= weights[id]
		if roll <= 0.0:
			return id
	return weights.keys()[0]
