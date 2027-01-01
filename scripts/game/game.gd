extends Node3D

const OPEN_FIELD_HELPERS: Array[NodePath] = [
	^"StragglerReturn", ^"ShrineKeeper", ^"MissionBoard", ^"TreasureKeeper"
]


func _enter_tree() -> void:
	var map := RunManager.map
	$WaveManager.wave_directory = map.wave_directory
	$EnemySpawner.enemy_directory = map.enemy_directory
	$EnemySpawner.miniboss_id = map.miniboss_id
	$EnemySpawner.boss_id = map.boss_id
	_add_terrain(load(map.scene_path))
	if map.overlay != null:
		add_child(map.overlay.instantiate())
	if map.is_defence:
		_remove_open_field_helpers()


func _ready() -> void:
	RunManager.start_run()
	QuestManager.start_run()
	var player := get_tree().get_first_node_in_group("player")
	var characters := CharacterCatalog.new()
	characters.apply_to_player(player)
	var start_weapon := characters.get_selected_definition().start_weapon
	get_tree().call_group("upgrade_system", "grant", start_weapon)
	var permanent_upgrades := PermanentUpgradeCatalog.new()
	permanent_upgrades.apply_to_player(player)
	permanent_upgrades.apply_to_run()
	_equip(player, characters.get_selected_definition())
	player.call("remember_start_speed")
	_add_pet(player)
	RunManager.grant_start_levels()


func _remove_open_field_helpers() -> void:
	for helper in OPEN_FIELD_HELPERS:
		get_node(helper).free()


func _add_pet(player: Node3D) -> void:
	var pet := PetCatalog.new().create_active_pet(player)
	if pet != null:
		add_child(pet)


func _add_terrain(scene: PackedScene) -> void:
	var terrain := scene.instantiate()
	terrain.set("focus", $CameraRig)
	add_child(terrain)
	move_child(terrain, 0)


func _equip(player: Node, hero: CharacterDefinition) -> void:
	var inventory := EquipmentInventory.new()
	inventory.apply_to(player, hero.id)
	var outfit := HeroOutfit.new(inventory.catalog)
	player.call("show_gear", outfit.create_mesh(hero.gear, inventory.get_worn(hero.id)))
