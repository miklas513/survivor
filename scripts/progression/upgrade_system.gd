extends Node
## Loads upgrade definitions and applies the chosen upgrade to the player / weapon.

const UPGRADE_DIR := "res://data/upgrades"

var definitions: Array[UpgradeDefinition] = []

var _levels: Dictionary = {}


func _ready() -> void:
	add_to_group("upgrade_system")
	_load_definitions()


func _load_definitions() -> void:
	# list_directory() also works in exported builds, where .tres files are remapped.
	for file_name in ResourceLoader.list_directory(UPGRADE_DIR):
		if not file_name.ends_with(".tres"):
			continue
		var resource: Resource = load(UPGRADE_DIR + "/" + file_name)
		if resource is UpgradeDefinition:
			var upgrade_def := resource as UpgradeDefinition
			definitions.append(upgrade_def)
			_levels[upgrade_def.id] = upgrade_def.start_level


func get_offers(count: int = 3) -> Array[UpgradeDefinition]:
	var pool: Array[UpgradeDefinition] = []
	for upgrade_def in definitions:
		if get_level(upgrade_def.id) < upgrade_def.max_level:
			pool.append(upgrade_def)

	pool.shuffle()

	var offers: Array[UpgradeDefinition] = []
	var offer_count := mini(count, pool.size())
	for i in offer_count:
		offers.append(pool[i])
	return offers


func get_level(id: StringName) -> int:
	return int(_levels.get(id, 0))


func apply(upgrade: UpgradeDefinition) -> void:
	if upgrade == null:
		return

	var player := get_tree().get_first_node_in_group("player")

	match upgrade.id:
		&"magic_bolt":
			if player != null:
				var pivot := player.get_node_or_null("WeaponPivot")
				if pivot != null and pivot.has_method("upgrade_weapon"):
					pivot.call("upgrade_weapon")
		&"fireball":
			if player != null:
				var fireball := player.get_node_or_null("FireballWeapon")
				if fireball != null:
					if bool(fireball.call("is_unlocked")):
						fireball.call("upgrade_weapon")
					else:
						fireball.call("unlock")
		&"orbit_blades":
			if player != null:
				var orbit := player.get_node_or_null("OrbitBlades")
				if orbit != null:
					if bool(orbit.call("is_unlocked")):
						orbit.call("upgrade_weapon")
					else:
						orbit.call("unlock")
		&"arcane_power":
			if player != null:
				player.call("apply_stat_bonus", &"damage_mult", 0.15)
		&"swift_hands":
			if player != null:
				player.call("apply_stat_bonus", &"attack_speed_mult", 0.12)
		&"vitality":
			if player != null:
				player.call("apply_stat_bonus", &"max_health", 20.0)
		&"quick_feet":
			if player != null:
				player.call("apply_stat_bonus", &"move_speed", 0.08)
		&"magnetism":
			if player != null:
				player.call("apply_stat_bonus", &"pickup_radius", 0.25)

	_levels[upgrade.id] = get_level(upgrade.id) + 1
