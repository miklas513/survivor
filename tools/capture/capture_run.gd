extends Node

const OUTPUT := "res://out/"
const SAVE_PATH := "user://capture.cfg"
const MAP_PATTERN := "res://data/maps/%s.tres"
const GAME_SCENE := "res://scenes/game/game.tscn"
const EQUIPMENT_SCENE := "res://scenes/equipment/equipment.tscn"
const DEFAULT_MAP := "cursed_forest"
const DEFAULT_HERO := "mage"
const OPTION_MARK := "="
const HEROES: Array[StringName] = [
	&"knight", &"rogue", &"berserker", &"druid", &"frost_witch", &"necromancer"
]
const WEAPONS: Array[StringName] = [
	&"fireball", &"poison_nova", &"chain_lightning", &"orbit_blades", &"meteor_strike"
]
const WEAPON_LEVELS := 4
const ULTRAS: Array[StringName] = [
	&"doom_meteor", &"world_orb", &"inferno_fireball", &"arcane_comet", &"legion_skull", &"glacier_shard"
]
const HERO_HEALTH := 9000.0
const GOLDEN_ANGLE := 2.399963
const SEED := 4
const RAGE_FRAMES := 60
const RUBBLE_FRAMES := 12
const RUBBLE_REACH := 9.0
const RIFT_FRAMES := 5
const TRAP_FRAMES := 14
const MARK_PROGRESS := 0.65
const LUNGE_POSES := {"wind_up": -1.0, "strike": 1.0, "settle": 0.45}
const LUNGE_PLACE := Vector3(3.0, 0.0, -0.4)
const BLOW_PLACE := Vector3(3.6, 0.0, -1.8)
const BLOW_PICTURES := 14
const CHARGED_SECONDS := 1.6

var _options := {"map": DEFAULT_MAP, "at": "-3,-2", "attack": "spikes"}
var _game: Node = null
var _hero: Node3D = null
var _spawner: Node = null
var _map: MapDefinition = null
var _roster: Array[EnemyDefinition] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_absolute(OUTPUT)
	SaveManager.save_path = SAVE_PATH
	SaveManager.reset_progress()
	for hero in HEROES:
		SaveManager.unlock_character(hero)
	for wish in OS.get_cmdline_user_args():
		if OPTION_MARK in wish:
			_options[wish.get_slice(OPTION_MARK, 0)] = wish.get_slice(OPTION_MARK, 1)
		else:
			await _shoot(wish)
	get_tree().quit()


func _shoot(wish: String) -> void:
	var shot := wish.get_slice(":", 0)
	var hero := wish.get_slice(":", 1) if ":" in wish else DEFAULT_HERO
	var shooter := "_shoot_" + shot
	if not has_method(shooter):
		push_error("capture_run: unknown shot %s" % shot)
		return
	await call(shooter, hero)


func _start(hero_id: String, wears_gear: bool) -> void:
	SaveManager.set_selected_character(StringName(hero_id))
	if wears_gear:
		_dress(hero_id)
	seed(SEED)
	_map = load(MAP_PATTERN % _options.map)
	RunManager.map = _map
	_game = (load(GAME_SCENE) as PackedScene).instantiate()
	add_child(_game)
	_game.process_mode = Node.PROCESS_MODE_PAUSABLE
	_hero = get_tree().get_first_node_in_group("player")
	_hero.max_health = HERO_HEALTH
	_hero.health = HERO_HEALTH
	var place: String = _options.at
	var start := Vector3(float(place.get_slice(",", 0)), 0.0, float(place.get_slice(",", 1)))
	_hero.global_position = start
	_game.get_node("CameraRig").global_position = start
	_spawner = _game.get_node("EnemySpawner")
	_spawner.process_mode = Node.PROCESS_MODE_DISABLED
	_read_roster()


func _read_roster() -> void:
	_roster.clear()
	for file in ResourceLoader.list_directory(_map.enemy_directory):
		if not file.ends_with(".tres"):
			continue
		var enemy := load(_map.enemy_directory.path_join(file)) as EnemyDefinition
		if enemy != null and enemy.id != _map.miniboss_id:
			_roster.append(enemy)


func _dress(hero_id: String) -> void:
	var inventory := EquipmentInventory.new()
	for slot in inventory.catalog.slots:
		var item := EquipmentItem.new()
		item.slot = slot.id
		item.rarity = &"epic"
		item.set_id = inventory.catalog.sets[0].id
		inventory.add(item)
		inventory.equip(StringName(hero_id), item)


func _stop() -> void:
	RunManager.abort_run()
	_game.free()
	await get_tree().process_frame


func _advance(frames: int) -> void:
	get_viewport().disable_3d = true
	for frame in frames:
		await get_tree().process_frame
		if RunManager.level_up_active:
			RunManager.consume_level_up()
			_game.get_node("LevelUpScreen").hide()
			get_tree().paused = false
	get_viewport().disable_3d = false


func _snap(shot: String) -> void:
	for frame in 3:
		await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(OUTPUT + shot + ".png")
	var view := get_viewport().get_viewport_rid()
	var seen := RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE
	var shade := RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW
	var triangles := RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME
	var calls := RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME
	print(
		(
			"STAT %s triangles %d+%d shadow, draws %d+%d shadow, textures %.1f MB"
			% [
				shot,
				RenderingServer.viewport_get_render_info(view, seen, triangles),
				RenderingServer.viewport_get_render_info(view, shade, triangles),
				RenderingServer.viewport_get_render_info(view, seen, calls),
				RenderingServer.viewport_get_render_info(view, shade, calls),
				Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
			]
		)
	)


func _place(scene_path: String, offset: Vector3) -> Node3D:
	return _spawner._spawn_at(load(scene_path), _hero.global_position + offset)


func _place_crowd(count: int, nearest: float, spread: float) -> void:
	for index in count:
		var angle := index * GOLDEN_ANGLE
		var enemy := _roster[index % _roster.size()]
		var away := nearest + sqrt(index) * spread
		_place(enemy.scene_path, Vector3(cos(angle) * 1.25, 0.0, sin(angle)) * away)


func _shoot_calm(hero_id: String) -> void:
	_start(hero_id, false)
	_place_crowd(6, 8.0, 1.0)
	_hero.joystick_input = Vector2(0.7, 0.4)
	await _advance(14)
	await _snap("calm_" + hero_id)
	await _stop()


func _shoot_hero(hero_id: String) -> void:
	_start(hero_id, false)
	_place_crowd(26, 3.6, 1.4)
	_hero.joystick_input = Vector2(0.5, 0.5)
	await _advance(20)
	await _snap("hero_" + hero_id)
	await _stop()


func _shoot_crowd(hero_id: String) -> void:
	_start(hero_id, true)
	_place_crowd(64, 3.0, 1.25)
	await _advance(16)
	await _snap("crowd_" + hero_id)
	await _stop()


func _shoot_miniboss(hero_id: String) -> void:
	_start(hero_id, true)
	_place_crowd(12, 5.0, 1.2)
	_place(_find_miniboss().scene_path, Vector3(3.2, 0.0, -2.4))
	await _advance(16)
	await _snap("miniboss_" + hero_id)
	await _stop()


func _find_miniboss() -> EnemyDefinition:
	for file in ResourceLoader.list_directory(_map.enemy_directory):
		var enemy := load(_map.enemy_directory.path_join(file)) as EnemyDefinition
		if enemy != null and enemy.id == _map.miniboss_id:
			return enemy
	push_error("capture_run: no miniboss in %s" % _map.enemy_directory)
	return null


func _shoot_boss(hero_id: String) -> void:
	_start(hero_id, true)
	var boss := _place("res://scenes/bosses/%s.tscn" % _map.boss_id, Vector3(4.6, 0.0, -3.0))
	_place_crowd(9, 5.0, 1.0)
	await _advance(6)
	boss.force_attack(StringName(_options.attack))
	_hero.joystick_input = Vector2(-0.6, 0.2)
	await _advance(16)
	_fill_marks(boss)
	await _snap("boss_%s" % _options.attack)
	await _stop()


func _fill_marks(boss: Node) -> void:
	for mark in boss.get_node("Telegraphs").find_children("*", "MeshInstance3D", true, false):
		mark.set_instance_shader_parameter(&"progress", MARK_PROGRESS)


func _shoot_strike(hero_id: String) -> void:
	_start(hero_id, true)
	var boss := _place("res://scenes/bosses/%s.tscn" % _map.boss_id, Vector3(4.6, 0.0, -3.0))
	await _advance(2)
	boss.force_attack(StringName(_options.attack))
	var telegraphs := boss.get_node("Telegraphs")
	telegraphs.child_entered_tree.connect(func(_mark: Node) -> void: boss.set_meta("marked", true))
	await _advance(14)
	for spike in 5:
		telegraphs.add_spike(_hero.global_position + Vector3(spike * 1.1 - 2.2, 0.0, 1.8))
	await _advance(4)
	_fill_marks(boss)
	await _snap("strike_%s" % _options.attack)
	await _stop()


func _shoot_rage(hero_id: String) -> void:
	_start(hero_id, true)
	var boss := _place("res://scenes/bosses/%s.tscn" % _map.boss_id, Vector3(4.2, 0.0, -1.0))
	await _advance(6)
	boss.process_mode = Node.PROCESS_MODE_PAUSABLE
	boss.force_attack(&"rage")
	await _advance(RAGE_FRAMES)
	await _snap("rage_" + _map.boss_id)
	await _stop()


func _shoot_rubble(hero_id: String) -> void:
	_start(hero_id, true)
	await _advance(6)
	for breakable in Breakable.find_near(get_tree(), _hero.global_position, RUBBLE_REACH):
		breakable.smash()
	await _advance(int(_options.get("after", RUBBLE_FRAMES)))
	await _snap("rubble_" + hero_id)
	await _stop()


func _shoot_rift(hero_id: String) -> void:
	_start(hero_id, true)
	await _advance(RIFT_FRAMES)
	await _snap("rift_" + hero_id)
	await _stop()


func _shoot_traps(hero_id: String) -> void:
	_start(hero_id, true)
	await _advance(2)
	var traps := _game.find_children("SpikeTrap*", "Node3D", true, false)
	var here := _hero.global_position
	traps.sort_custom(
		func(a: Node3D, b: Node3D) -> bool:
			return a.global_position.distance_to(here) < b.global_position.distance_to(here)
	)
	traps[1].call("_begin", 1)
	traps[2].call("_begin", 2)
	await _advance(TRAP_FRAMES)
	traps[1].get_node("DangerCircle").show_progress(MARK_PROGRESS)
	await _snap("traps_" + hero_id)
	await _stop()


func _shoot_storm(hero_id: String) -> void:
	_start(hero_id, true)
	var boss := _place("res://scenes/bosses/%s.tscn" % _map.boss_id, Vector3(4.6, 0.0, -3.0))
	_place_crowd(20, 4.0, 1.2)
	await _advance(6)
	boss.force_attack(StringName(_options.attack))
	var storm := _game.find_children("Sandstorm", "", true, false)[0]
	storm.get_node("Sand").material.set("shader_parameter/strength", 1.0)
	await _advance(16)
	_fill_marks(boss)
	await _snap("storm_" + hero_id)
	await _stop()


func _shoot_effects(hero_id: String) -> void:
	_start(hero_id, true)
	for weapon in WEAPONS:
		for level in WEAPON_LEVELS:
			get_tree().call_group("upgrade_system", "grant", weapon)
	_place_crowd(34, 3.5, 1.3)
	await _advance(75)
	await _snap("effects_" + hero_id)
	await _stop()


func _shoot_scenery(hero_id: String) -> void:
	_start(hero_id, false)
	_game.get_node("HUD").hide()
	_game.get_node("TouchControls").hide()
	await _advance(6)
	_hero.process_mode = Node.PROCESS_MODE_DISABLED
	var camera := Camera3D.new()
	camera.fov = 34.0
	_game.add_child(camera)
	var here := _hero.global_position
	camera.look_at_from_position(here + Vector3(0.0, 6.0, 11.0), here + Vector3(0.0, 0.9, -1.5))
	camera.make_current()
	await _snap("scenery_" + hero_id)
	await _stop()


func _shoot_preview(hero_id: String) -> void:
	SaveManager.set_selected_character(StringName(hero_id))
	_dress(hero_id)
	var menu := (load(EQUIPMENT_SCENE) as PackedScene).instantiate()
	add_child(menu)
	if _options.has("rarity"):
		_dress_preview(menu.get_node("%HeroPreview").get_body(), hero_id)
	await _snap("preview_%s%s" % [hero_id, _options.get("rarity", "")])
	menu.free()


func _dress_preview(body: CreatureBody, hero_id: String) -> void:
	var catalog := EquipmentCatalog.new()
	var hero := CharacterCatalog.new().get_definition(StringName(hero_id))
	var set_id := StringName(_options.get("set", "guardian"))
	var worn := _create_outfit(catalog, StringName(_options.rarity), set_id)
	body.wear(HeroOutfit.new(catalog).create_mesh(hero.gear, worn))


func _shoot_goals(hero_id: String) -> void:
	_start(hero_id, true)
	_place_crowd(8, 6.5, 0.8)
	_add_goal("portal", Vector3(-4.6, 0.0, -1.6))
	var shrine := (load("res://scenes/events/shrine.tscn") as PackedScene).instantiate()
	shrine.definition = load("res://data/shrines/%s.tres" % _options.get("shrine", "wisdom"))
	_put(shrine, Vector3(0.6, 0.0, -4.4))
	shrine.get_node("ChargeCircle").charge = CHARGED_SECONDS
	var chest := (load("res://scenes/events/treasure_chest.tscn") as PackedScene).instantiate()
	chest.definition = load("res://data/treasure/treasure_chest.tres")
	_put(chest, Vector3(5.2, 0.0, -0.6))
	for place: Vector3 in [Vector3(-1.9, 0.6, 1.4), Vector3(-2.9, 0.6, 2.6)]:
		var crystal := (load("res://scenes/quests/cursed_crystal.tscn") as PackedScene).instantiate()
		_put(crystal, place)
		crystal.set_physics_process(false)
	var loot := (load("res://scenes/equipment/loot_drop.tscn") as PackedScene).instantiate()
	loot.icon = load("res://assets/icons/goals/goal_chest.webp")
	loot.color = Color(0.72, 0.38, 1.0)
	_put(loot, Vector3(2.3, 0.0, 2.6))
	loot._item.position = Vector3.UP * loot.REST_HEIGHT
	loot._show_light(1.0)
	await _advance(20)
	if _options.has("open"):
		chest._open()
		await _advance(18)
	await _snap("goals_" + hero_id)
	await _stop()


func _add_goal(scene: String, offset: Vector3) -> Node3D:
	var goal := (load("res://scenes/events/%s.tscn" % scene) as PackedScene).instantiate() as Node3D
	_put(goal, offset)
	return goal


func _put(object: Node3D, offset: Vector3) -> void:
	_game.add_child(object)
	object.global_position = _hero.global_position + offset


func _shoot_strokes(hero_id: String) -> void:
	_start(hero_id, true)
	_place_crowd(14, 4.0, 1.1)
	await _advance(12)
	var here := _hero.global_position
	var thorns := _wear_effect("forest_crown")
	thorns._burst()
	var treads := _wear_effect("hell_treads")
	for step in 4:
		_hero.global_position = here + Vector3(1.6 + step, 0.0, 2.4)
		treads._last_place = Vector3.INF
		treads._lay_fire()
	_hero.global_position = here
	_hero.get_node("PoisonNova")._show_cloud()
	await _advance(3)
	var path: PackedVector3Array = [here + Vector3.UP]
	for spot: Vector3 in [Vector3(-2.6, 0.9, -2.2), Vector3(-5.0, 0.9, -1.0), Vector3(-6.6, 0.9, 1.4)]:
		path.append(here + spot)
	_game.add_child(WeaponEffects.lightning(path, Color(0.62, 0.86, 1.0)))
	_hero.get_node("SwordSlash")._show_slash(Vector3(0.9, 0.0, -0.5).normalized())
	await _advance(2)
	await _snap("strokes_" + hero_id)
	await _stop()


func _wear_effect(id: String) -> Node3D:
	var effect := (load("res://scenes/equipment/effects/%s.tscn" % id) as PackedScene).instantiate()
	_hero.add_child(effect)
	return effect


func _shoot_lunge(hero_id: String) -> void:
	_start(hero_id, true)
	var boss := _place("res://scenes/bosses/%s.tscn" % _map.boss_id, LUNGE_PLACE)
	await _advance(2)
	var body := boss.get_node("Body") as MeshInstance3D
	boss.process_mode = Node.PROCESS_MODE_DISABLED
	await _snap("lunge_rest")
	for kind: String in AttackMotion.Kind:
		body.set_instance_shader_parameter(AttackMotion.KIND_PARAMETER, AttackMotion.Kind[kind])
		for pose: String in LUNGE_POSES:
			body.set_instance_shader_parameter(AttackMotion.STRIKE_PARAMETER, LUNGE_POSES[pose])
			await _snap("lunge_%s_%s" % [kind.to_lower(), pose])
	await _stop()


func _shoot_blow(hero_id: String) -> void:
	_start(hero_id, true)
	var boss := _place("res://scenes/bosses/%s.tscn" % _map.boss_id, BLOW_PLACE)
	await _advance(2)
	boss.process_mode = Node.PROCESS_MODE_PAUSABLE
	boss.force_attack(StringName(_options.attack))
	for step in BLOW_PICTURES:
		await _snap("blow_%02d" % step)
	await _stop()


func _shoot_marks(hero_id: String) -> void:
	_start(hero_id, true)
	_place_crowd(10, 5.0, 0.8)
	for pet: String in ["owl", "fox", "wolf", "fairy"]:
		var companion := (load("res://scenes/pets/%s.tscn" % pet) as PackedScene).instantiate()
		_game.add_child(companion)
		companion.accompany(_hero, load("res://data/pets/%s.tres" % pet), 3)
	for hazard: Array in [["explosive_barrel", -5.4, 1.6], ["spore_pod", 5.6, 1.6]]:
		var scene := load("res://scenes/hazards/%s.tscn" % hazard[0]) as PackedScene
		var breakable := scene.instantiate()
		_put(breakable, Vector3(hazard[1], 0.0, hazard[2]))
		breakable.get_node("DangerCircle").show_progress(MARK_PROGRESS)
	for index in ULTRAS.size():
		var shot := (load("res://scenes/weapons/ultra/%s.tscn" % ULTRAS[index]) as PackedScene).instantiate()
		_put(shot, Vector3(index * 1.9 - 4.7, 1.2, -4.6))
		shot.process_mode = Node.PROCESS_MODE_DISABLED
	await _advance(30)
	await _snap("marks_" + hero_id)
	await _stop()


func _shoot_heroes(hero_id: String) -> void:
	_start(hero_id, false)
	_hide_overlays()
	_hero.hide()
	var catalog := EquipmentCatalog.new()
	var outfit := HeroOutfit.new(catalog)
	var heroes := CharacterCatalog.new().get_definitions()
	for index in heroes.size():
		var place := Vector3((index - 3) * 2.5, 0.0, -3.6)
		_pose_hero(heroes[index], place, 0.9, [1.0, -1.0, 0.0])
		_pose_hero(heroes[index], place + Vector3(0.6, 0.0, 2.7), PI, [0.0, -1.0, 0.0])
		_pose_hero(heroes[index], place + Vector3(0.0, 0.0, 5.2), -0.9, [0.0, 0.5, 0.0])
		var dressed := _pose_hero(heroes[index], place + Vector3(0.6, 0.0, 7.6), 0.9, [1.0, -1.0, 0.0])
		var rarity := catalog.rarities[index % catalog.rarities.size()]
		var set_id := catalog.sets[index % catalog.sets.size()].id
		dressed.wear(outfit.create_mesh(heroes[index].gear, _create_outfit(catalog, rarity.id, set_id)))
	await _advance(4)
	await _snap("heroes")
	await _stop()


func _hide_overlays() -> void:
	_game.get_node("HUD").hide()
	_game.get_node("TouchControls").hide()


func _pose_hero(
	hero: CharacterDefinition, offset: Vector3, yaw: float, pose: Array[float]
) -> CreatureBody:
	var body := CreatureBody.new()
	body.mesh = hero.model
	_put(body, offset)
	body.rotation.y = yaw
	body._look_around()
	body._show(CreatureBody.STANDING_PARAMETER, pose[0])
	body._show(CreatureBody.SWING_PARAMETER, pose[1])
	body._show(CreatureBody.DASHING_PARAMETER, pose[2])
	return body


func _create_outfit(
	catalog: EquipmentCatalog, rarity: StringName, set_id: StringName
) -> Dictionary[StringName, EquipmentItem]:
	var worn: Dictionary[StringName, EquipmentItem] = {}
	for slot in catalog.slots:
		var item := EquipmentItem.new()
		item.slot = slot.id
		item.rarity = rarity
		item.set_id = set_id
		worn[slot.id] = item
	return worn


func _shoot_companions(hero_id: String) -> void:
	_start(hero_id, false)
	_hide_overlays()
	var places := {
		"pets/fox": Vector3(-4.0, 0.0, -1.5),
		"pets/wolf": Vector3(-4.2, 0.0, 1.6),
		"pets/owl": Vector3(-1.6, 0.0, 2.6),
		"pets/fairy": Vector3(1.6, 0.0, 2.6),
		"heroes/traits/bone_servant": Vector3(3.2, 0.0, -1.5),
		"equipment/effects/shadow_twin": Vector3(4.0, 0.0, 1.6),
	}
	for scene: String in places:
		var companion := (load("res://scenes/%s.tscn" % scene) as PackedScene).instantiate()
		companion.process_mode = Node.PROCESS_MODE_DISABLED
		_put(companion, places[scene])
		companion.rotation.y = 0.9 if places[scene].x < 0.0 else -0.9
		companion.get_node("Body").walk(0.2)
	await _advance(4)
	await _snap("companions")
	await _stop()


func _shoot_wardrobe(hero_id: String) -> void:
	_start(hero_id, false)
	_hide_overlays()
	_hero.hide()
	var catalog := EquipmentCatalog.new()
	var outfit := HeroOutfit.new(catalog)
	var hero := CharacterCatalog.new().get_definition(StringName(hero_id))
	for row in catalog.sets.size():
		for column in catalog.rarities.size():
			var place := Vector3((column - 1.5) * 3.2, 0.0, row * 2.5 - 2.6)
			var body := _pose_hero(hero, place, 0.9, [1.0, -1.0, 0.0])
			var worn := _create_outfit(catalog, catalog.rarities[column].id, catalog.sets[row].id)
			body.wear(outfit.create_mesh(hero.gear, worn))
	await _advance(4)
	await _snap("wardrobe_" + hero_id)
	await _stop()
