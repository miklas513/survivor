extends Node

const CREATURE_BUDGETS: Dictionary[String, int] = {
	"res://scenes/enemies/skeleton.tscn": 1500,
	"res://scenes/enemies/goblin.tscn": 1100,
	"res://scenes/enemies/zombie.tscn": 1150,
	"res://scenes/enemies/shadow_bat.tscn": 950,
	"res://scenes/enemies/skeleton_champion.tscn": 2000,
	"res://scenes/enemies/skeleton_warlord.tscn": 2300,
	"res://scenes/enemies/rat.tscn": 1000,
	"res://scenes/enemies/ghost.tscn": 1050,
	"res://scenes/enemies/ghoul.tscn": 1350,
	"res://scenes/enemies/gargoyle.tscn": 1650,
	"res://scenes/enemies/haunted_armor.tscn": 1700,
	"res://scenes/enemies/executioner.tscn": 2400,
	"res://scenes/enemies/shade.tscn": 1050,
	"res://scenes/enemies/shadow_hound.tscn": 1300,
	"res://scenes/enemies/void_spider.tscn": 1350,
	"res://scenes/enemies/void_brute.tscn": 1500,
	"res://scenes/enemies/shadow_knight.tscn": 1700,
	"res://scenes/enemies/soul_eater.tscn": 2400,
	"res://scenes/enemies/crystal_spider.tscn": 1350,
	"res://scenes/enemies/stone_golem.tscn": 1450,
	"res://scenes/enemies/crystal_golem.tscn": 1700,
	"res://scenes/enemies/mine_warden.tscn": 2400,
	"res://scenes/enemies/frost_wolf.tscn": 1350,
	"res://scenes/enemies/frost_wisp.tscn": 1250,
	"res://scenes/enemies/yeti.tscn": 1500,
	"res://scenes/enemies/frost_knight.tscn": 1900,
	"res://scenes/enemies/yeti_chief.tscn": 2400,
	"res://scenes/enemies/toad.tscn": 1300,
	"res://scenes/enemies/mosquito.tscn": 1350,
	"res://scenes/enemies/bog_spider.tscn": 1400,
	"res://scenes/enemies/bog_troll.tscn": 1500,
	"res://scenes/enemies/treant.tscn": 1700,
	"res://scenes/enemies/elder_treant.tscn": 2400,
	"res://scenes/enemies/scarab.tscn": 1200,
	"res://scenes/enemies/locust.tscn": 1350,
	"res://scenes/enemies/mummy.tscn": 1500,
	"res://scenes/enemies/jackal.tscn": 1350,
	"res://scenes/enemies/tomb_guard.tscn": 1800,
	"res://scenes/enemies/sphinx_golem.tscn": 2400,
	"res://scenes/enemies/fire_imp.tscn": 1300,
	"res://scenes/enemies/flame_skull.tscn": 1350,
	"res://scenes/enemies/hellhound.tscn": 1450,
	"res://scenes/enemies/demon_brute.tscn": 1550,
	"res://scenes/enemies/hell_knight.tscn": 1900,
	"res://scenes/enemies/infernal_smith.tscn": 2400,
	"res://scenes/bosses/forest_king.tscn": 3300,
	"res://scenes/bosses/siege_lord.tscn": 3300,
	"res://scenes/bosses/vampire_count.tscn": 3300,
	"res://scenes/bosses/shadow_lord.tscn": 3300,
	"res://scenes/bosses/crystal_queen.tscn": 3300,
	"res://scenes/bosses/frost_dragon.tscn": 3300,
	"res://scenes/bosses/hydra.tscn": 3300,
	"res://scenes/bosses/pharaoh.tscn": 3300,
	"res://scenes/bosses/hell_lord.tscn": 4600,
}
const PETS: Array[String] = ["fox", "wolf", "owl", "fairy"]
const PET_PATTERN := "res://scenes/pets/%s.tscn"
const PET_BUDGET := 1200
const PROJECTILES: Array[String] = [
	"orbit_blade",
	"dagger",
	"axe",
	"fireball",
	"magic_bolt",
	"ice_shard",
	"nature_orb",
	"soul_skull",
	"meteor",
	"xp_crystal",
	"health_orb"
]
const MODEL_PATTERN := "res://assets/models/%s.res"
const PROJECTILE_BUDGET := 350
const HERO_BUDGET := 1850
const GEAR_BUDGET := 1900
const CONTACT_REACH := 1.1
const SMALLEST_SHOT := 0.28
const CHEST_BAND := Vector2(0.8, 1.4)
const HERO_CHEST := 0.25
const SCENERY_BUDGETS: Dictionary[String, int] = {
	"res://scenes/game/pine.tscn": 500,
	"res://scenes/game/oak.tscn": 500,
	"res://scenes/game/dead_tree.tscn": 1200,
	"res://scenes/game/boulder.tscn": 450,
	"res://scenes/game/fallen_log.tscn": 900,
	"res://scenes/hazards/thicket.tscn": 1962,
	"res://scenes/game/castle_wall.tscn": 1100,
	"res://scenes/game/castle_column.tscn": 900,
	"res://scenes/hazards/cracked_wall.tscn": 600,
	"res://scenes/game/shadow_tree.tscn": 1100,
	"res://scenes/game/void_crystal.tscn": 650,
	"res://scenes/game/shadow_lantern.tscn": 1150,
	"res://scenes/game/mine_wall.tscn": 1300,
	"res://scenes/game/rock_pillar.tscn": 1250,
	"res://scenes/game/crystal_cluster.tscn": 650,
	"res://scenes/game/mine_cart.tscn": 1150,
	"res://scenes/hazards/explosive_barrel.tscn": 1350,
	"res://scenes/game/snow_pine.tscn": 500,
	"res://scenes/game/frozen_rock.tscn": 1250,
	"res://scenes/game/ice_spire.tscn": 750,
	"res://scenes/game/frozen_traveller.tscn": 1100,
	"res://scenes/hazards/ice_pillar.tscn": 1500,
	"res://scenes/game/mangrove.tscn": 1200,
	"res://scenes/game/mossy_rock.tscn": 1250,
	"res://scenes/game/sunken_boat.tscn": 1100,
	"res://scenes/hazards/spore_pod.tscn": 1400,
	"res://scenes/game/ruin_wall.tscn": 600,
	"res://scenes/game/obelisk.tscn": 250,
	"res://scenes/game/sand_column.tscn": 1000,
	"res://scenes/game/cactus.tscn": 1150,
	"res://scenes/game/buried_statue.tscn": 950,
	"res://scenes/hazards/spike_trap.tscn": 450,
	"res://scenes/game/basalt_pillar.tscn": 1300,
	"res://scenes/game/charred_tree.tscn": 950,
	"res://scenes/game/lava_pool.tscn": 1250,
	"res://scenes/game/stone_bridge.tscn": 700,
	"res://scenes/game/siege_remains.tscn": 1050,
	"res://scenes/events/portal.tscn": 1900,
	"res://scenes/events/shrine.tscn": 1900,
	"res://scenes/events/treasure_chest.tscn": 1500,
	"res://scenes/quests/cursed_crystal.tscn": 420,
}
const COVER_PATTERNS: Array[String] = [
	"res://assets/models/ground_cover_%d.res",
	"res://assets/models/castle_floor_%d.res",
	"res://assets/models/shadow_floor_%d.res",
	"res://assets/models/mine_floor_%d.res",
	"res://assets/models/ice_floor_%d.res",
	"res://assets/models/swamp_floor_%d.res",
	"res://assets/models/desert_floor_%d.res",
	"res://assets/models/inferno_floor_%d.res"
]
const COVER_VARIANTS := 4
const COVER_BUDGET := 1550
const COVER_HEIGHT := 0.75
const LARGEST_TEXTURE := 512
const LEAST_SWING := 0.3
const LEAST_WIDTH_SHARE := 0.8
const LEAST_HEIGHT_SHARE := 0.9
const LOW_BEASTS: Array[String] = [
	"res://scenes/enemies/rat.tscn",
	"res://scenes/enemies/shadow_hound.tscn",
	"res://scenes/enemies/frost_wolf.tscn",
	"res://scenes/enemies/toad.tscn",
	"res://scenes/enemies/bog_spider.tscn",
	"res://scenes/enemies/scarab.tscn",
	"res://scenes/enemies/jackal.tscn",
	"res://scenes/enemies/hellhound.tscn"
]
const LOW_BEAST_SHARE := 0.6
const TRAP_SCENE := "res://scenes/hazards/spike_trap.tscn"
const TRAP_BLAST := 1.8
const RIVER_SCENE := "res://scenes/hazards/lava_river.tscn"
const LAVA_HALF_WIDTH := "const float LAVA_HALF_WIDTH = "
const HIGHEST_BANK := 0.6
const CHARGE_SCENE := "res://scenes/events/charge_circle.tscn"
const BOSSES: Array[String] = [
	"res://scenes/bosses/hydra.tscn",
	"res://scenes/bosses/forest_king.tscn",
	"res://scenes/bosses/siege_lord.tscn",
	"res://scenes/bosses/vampire_count.tscn",
	"res://scenes/bosses/shadow_lord.tscn",
	"res://scenes/bosses/crystal_queen.tscn",
	"res://scenes/bosses/frost_dragon.tscn",
	"res://scenes/bosses/pharaoh.tscn",
	"res://scenes/bosses/hell_lord.tscn",
]
const WIND_UP_SECONDS := 0.5
const SETTLED_SECONDS := 0.65
const CLEAR_POSE := 0.5

var _failures: Array[String] = []
var _settled_bosses := 0


func _ready() -> void:
	for scene_path in CREATURE_BUDGETS:
		_check_creature(scene_path)
	for hero in CharacterCatalog.new().get_definitions():
		_check_hero(hero)
		_check_headwear(hero)
	for pet in PETS:
		_check_pet(PET_PATTERN % pet)
	for projectile in PROJECTILES:
		_check_projectile(MODEL_PATTERN % projectile)
	await _check_health_bar()
	for scene_path in SCENERY_BUDGETS:
		_check_scenery(scene_path)
	for pattern in COVER_PATTERNS:
		for variant in range(1, COVER_VARIANTS + 1):
			_check_ground_cover(pattern % variant)
	_check_spike_trap()
	_check_lava_river()
	_check_charge_circle()
	_check_sector_reach()
	for boss in BOSSES:
		_check_strike_data(boss)
		_check_boss_strikes(boss)
	_check_strike_kinds()
	await _check_interrupted_strike()
	_expect(_settled_bosses == BOSSES.size(), "every boss was watched until it came to rest")
	_finish()


func _check_creature(scene_path: String) -> void:
	var creature := (load(scene_path) as PackedScene).instantiate()
	var body := creature.get_node("Body") as MeshInstance3D
	_expect(body.material_override == null, "%s shows its baked material" % scene_path)
	_expect(
		_count_triangles(body.mesh) <= CREATURE_BUDGETS[scene_path],
		"%s keeps its budget" % scene_path
	)
	_check_motion(body.mesh, scene_path)
	_check_material(body.mesh, scene_path)
	_check_fits_collision(creature, body, scene_path)
	creature.free()


func _check_hero(hero: CharacterDefinition) -> void:
	var id := hero.id
	_expect(_count_triangles(hero.model) <= HERO_BUDGET, "%s keeps its budget" % id)
	_expect(_count_triangles(hero.gear) <= GEAR_BUDGET, "gear of %s keeps its budget" % id)
	_check_motion(hero.model, id)
	_check_material(hero.model, id)
	_check_material(hero.gear, "gear of %s" % id)


func _check_headwear(hero: CharacterDefinition) -> void:
	var catalog := EquipmentCatalog.new()
	var item := EquipmentItem.new()
	item.slot = HeroOutfit.HELMET
	item.set_id = catalog.sets[0].id
	item.rarity = &"common"
	var worn: Dictionary[StringName, EquipmentItem] = {HeroOutfit.HELMET: item}
	var body := CreatureBody.new()
	body.mesh = hero.model
	add_child(body)
	body.wear(HeroOutfit.new(catalog).create_mesh(hero.gear, worn))
	_expect(
		body.get_instance_shader_parameter(&"bare_head") == 1.0,
		"%s takes the own helmet off" % hero.id
	)
	body.wear(
		HeroOutfit.new(catalog).create_mesh(hero.gear, {} as Dictionary[StringName, EquipmentItem])
	)
	_expect(
		body.get_instance_shader_parameter(&"bare_head") == 0.0,
		"%s puts the own helmet back on" % hero.id
	)
	body.free()


func _check_pet(scene_path: String) -> void:
	var pet := (load(scene_path) as PackedScene).instantiate()
	var body := pet.find_children("*", "CreatureBody", true, false)[0] as MeshInstance3D
	_expect(body.material_override == null, "%s shows its baked material" % scene_path)
	_expect(_count_triangles(body.mesh) <= PET_BUDGET, "%s keeps its budget" % scene_path)
	_check_material(body.mesh, scene_path)
	pet.free()


func _check_projectile(path: String) -> void:
	var mesh := load(path) as Mesh
	_expect(_count_triangles(mesh) <= PROJECTILE_BUDGET, "%s keeps its budget" % path)
	_expect(mesh.surface_get_arrays(0)[Mesh.ARRAY_CUSTOM0] != null, "%s knows its picture" % path)


func _check_health_bar() -> void:
	var enemy := (load("res://scenes/enemies/skeleton.tscn") as PackedScene).instantiate()
	add_child(enemy)
	await get_tree().process_frame
	var bar := enemy.get_node("HealthBar") as Node3D
	_expect(not bar.visible, "an unhurt enemy shows no health bar")
	enemy.take_damage(1.0)
	_expect(bar.visible, "a hurt enemy shows its health bar")
	enemy.free()


func _check_motion(mesh: Mesh, subject: String) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var swings: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var flaps: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	var strongest := 0.0
	var weakest := 0.0
	var strongest_flap := 0.0
	for swing in swings:
		strongest = maxf(strongest, swing.x)
		weakest = minf(weakest, swing.x)
	for flap in flaps:
		strongest_flap = maxf(strongest_flap, flap.y)
	_expect(
		strongest_flap > LEAST_SWING or (strongest > LEAST_SWING and weakest < -LEAST_SWING),
		"%s swings its limbs in turn or beats its wings" % subject
	)
	_expect(arrays[Mesh.ARRAY_CUSTOM0] != null, "%s knows its picture and its knees" % subject)


func _check_material(mesh: Mesh, subject: String) -> void:
	for surface in mesh.get_surface_count():
		var material := mesh.surface_get_material(surface) as ShaderMaterial
		_expect(material != null, "%s has a material on surface %d" % [subject, surface])
		if material == null:
			continue
		for map: String in ["color_map", "form_map"]:
			var texture := material.get_shader_parameter(map) as CompressedTexture2D
			_expect(
				texture != null and texture.get_width() <= LARGEST_TEXTURE,
				"%s has a small %s" % [subject, map]
			)


func _check_fits_collision(creature: Node, body: MeshInstance3D, scene_path: String) -> void:
	var shape_node := (
		creature.find_children("*", "CollisionShape3D", true, false)[0] as CollisionShape3D
	)
	var capsule := shape_node.shape as CapsuleShape3D
	if capsule == null:
		_check_fits_ball(shape_node, body, scene_path)
		return
	var is_low := scene_path in LOW_BEASTS
	var least_height := LOW_BEAST_SHARE if is_low else LEAST_HEIGHT_SHARE
	var least_width := LOW_BEAST_SHARE if is_low else LEAST_WIDTH_SHARE
	var room := body.transform * body.mesh.get_aabb()
	_expect(
		room.size.y >= capsule.height * least_height,
		"%s fills the height it is hit in" % scene_path
	)
	_expect(
		room.size.x >= capsule.radius * 2.0 * least_width,
		"%s fills the width it is hit in" % scene_path
	)
	_check_is_fair(body, capsule, scene_path)


func _check_fits_ball(
	shape_node: CollisionShape3D, body: MeshInstance3D, scene_path: String
) -> void:
	var ball := shape_node.shape as SphereShape3D
	var room := body.transform * body.mesh.get_aabb()
	_expect(room.has_point(shape_node.position), "%s flies where it is hit" % scene_path)
	_expect(
		room.size.x >= ball.radius * 2.0 * LEAST_WIDTH_SHARE,
		"%s fills the width it is hit in" % scene_path
	)


func _check_is_fair(body: MeshInstance3D, capsule: CapsuleShape3D, scene_path: String) -> void:
	if not scene_path.contains("enemies"):
		return
	var half_width := 0.0
	var front := 0.0
	var arrays := body.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var flaps: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for index in vertices.size():
		var place := body.transform * vertices[index]
		var is_wing := flaps[index].y > 0.0
		if is_wing or place.y < CHEST_BAND.x or place.y > CHEST_BAND.y:
			continue
		half_width = maxf(half_width, absf(place.x))
		front = maxf(front, absf(place.z))
	_expect(front + HERO_CHEST <= CONTACT_REACH + 0.1, "%s hurts when it touches" % scene_path)
	_expect(
		half_width <= capsule.radius + SMALLEST_SHOT, "%s lets no shot pass through" % scene_path
	)


func _check_scenery(scene_path: String) -> void:
	var scenery := (load(scene_path) as PackedScene).instantiate()
	var body := scenery as MeshInstance3D
	if body == null:
		body = scenery.find_children("*", "MeshInstance3D", true, false).front()
	var triangles := _count_triangles(body.mesh)
	_expect(
		triangles > 0 and triangles <= SCENERY_BUDGETS[scene_path],
		"%s keeps its budget" % scene_path
	)
	scenery.free()


func _check_ground_cover(path: String) -> void:
	var mesh := load(path) as Mesh
	_expect(_count_triangles(mesh) <= COVER_BUDGET, "%s keeps its budget" % path)
	_expect(mesh.get_aabb().end.y < COVER_HEIGHT, "%s hides no enemy" % path)


func _check_spike_trap() -> void:
	var trap := (load(TRAP_SCENE) as PackedScene).instantiate()
	var plate := trap.get_node("Plate") as MeshInstance3D
	var room := plate.transform * plate.mesh.get_aabb()
	_expect(
		room.size.x >= TRAP_BLAST * 2.0 and room.size.z >= TRAP_BLAST * 2.0,
		"the plate of a spike trap covers the ground it hurts on"
	)
	trap.free()


func _check_lava_river() -> void:
	var river := (load(RIVER_SCENE) as PackedScene).instantiate() as MeshInstance3D
	var plane := river.mesh as PlaneMesh
	var shader := (plane.material as ShaderMaterial).shader.code
	var half_width := shader.get_slice(LAVA_HALF_WIDTH, 1).get_slice(";", 0).to_float()
	var burn := river.get_node("Burn")
	var solid := river.get_node("Solid/CollisionShape3D") as CollisionShape3D
	var block := (solid.shape as BoxShape3D).size
	_expect(half_width >= burn.radius, "the lava is never narrower than the ground it burns on")
	_expect(half_width * 2.0 >= block.z, "ground enemies stop at the lava, not before it")
	_expect(
		plane.size.x >= (burn.half_length + burn.radius) * 2.0,
		"the lava is never shorter than the ground it burns on"
	)
	var bank := river.get_node("Bank") as MeshInstance3D
	_expect(bank.mesh.get_aabb().end.y < HIGHEST_BANK, "the bank stones hide nobody")
	river.free()


func _check_charge_circle() -> void:
	var circle := (load(CHARGE_SCENE) as PackedScene).instantiate() as ChargeCircle
	var plane := (circle.get_node("Ring") as MeshInstance3D).mesh as PlaneMesh
	_expect(
		is_equal_approx(plane.size.x, circle.radius * 2.0), "the drawn circle ends where it charges"
	)
	circle.free()


func _check_sector_reach() -> void:
	for arc: float in [90.0, WeaponEffects.FULL_CIRCLE]:
		var effect := WeaponEffects.sector(0.5, arc, Color.WHITE)
		var room := effect.mesh.get_aabb()
		_expect(is_equal_approx(room.position.z, -1.0), "a sector of %d reaches its radius" % arc)
		effect.free()


func _check_boss_strikes(scene_path: String) -> void:
	var boss := _place_still_boss(scene_path)
	var body := boss.get_node("Body") as MeshInstance3D
	_expect(boss.get_node_or_null("AttackMotion") is AttackMotion, "%s has a motion" % scene_path)
	_expect(body.extra_cull_margin >= AttackMotion.REACH_MARGIN, "%s stays in sight" % scene_path)
	_expect(is_zero_approx(_read_strike(body)), "%s starts at rest" % scene_path)
	boss.emit_signal("attack_telegraphed", &"rain", WIND_UP_SECONDS)
	await get_tree().create_timer(WIND_UP_SECONDS - AttackMotion.THRUST_SECONDS).timeout
	_expect(_read_strike(body) < -CLEAR_POSE, "%s winds up before an attack" % scene_path)
	boss.emit_signal("attack_started", &"rain")
	_expect(
		is_equal_approx(_read_strike(body), AttackMotion.THRUST_FORWARD),
		"%s strikes at the moment the attack starts" % scene_path
	)
	await get_tree().create_timer(SETTLED_SECONDS).timeout
	_expect(is_zero_approx(_read_strike(body)), "%s returns to rest" % scene_path)
	_settled_bosses += 1
	boss.free()


func _check_strike_kinds() -> void:
	var boss := _place_still_boss(BOSSES[0])
	var body := boss.get_node("Body") as MeshInstance3D
	var seen: Array[int] = []
	for kind: StringName in [&"spikes", &"charge", &"summon"]:
		boss.emit_signal("attack_telegraphed", kind, WIND_UP_SECONDS)
		await get_tree().create_timer(WIND_UP_SECONDS * 0.5).timeout
		seen.append(body.get_instance_shader_parameter(AttackMotion.KIND_PARAMETER))
	_expect(seen == [0, 1, 2], "blow, charge and cast use poses of their own, got %s" % [seen])
	boss.free()


func _check_interrupted_strike() -> void:
	var boss := _place_still_boss(BOSSES[0])
	var body := boss.get_node("Body") as MeshInstance3D
	boss.emit_signal("attack_telegraphed", &"spikes", WIND_UP_SECONDS)
	await get_tree().create_timer(WIND_UP_SECONDS * 0.6).timeout
	boss.emit_signal("attack_telegraphed", &"rage", WIND_UP_SECONDS)
	await get_tree().create_timer(WIND_UP_SECONDS - AttackMotion.THRUST_SECONDS).timeout
	_expect(_read_strike(body) < -CLEAR_POSE, "an interrupted boss winds up for its rage")
	boss.emit_signal("attack_started", &"rage")
	await get_tree().create_timer(SETTLED_SECONDS).timeout
	_expect(is_zero_approx(_read_strike(body)), "a boss comes to rest after its rage")
	boss.emit_signal("attack_telegraphed", &"spikes", WIND_UP_SECONDS)
	await get_tree().create_timer(WIND_UP_SECONDS + SETTLED_SECONDS).timeout
	_expect(is_zero_approx(_read_strike(body)), "an abandoned attack ends in the rest pose")
	boss.emit_signal("attack_telegraphed", &"spikes", WIND_UP_SECONDS)
	boss.free()
	await get_tree().process_frame


func _check_strike_data(scene_path: String) -> void:
	var boss := (load(scene_path) as PackedScene).instantiate()
	var mesh := (boss.get_node("Body") as MeshInstance3D).mesh
	var arrays := mesh.surface_get_arrays(0)
	_expect(arrays[Mesh.ARRAY_CUSTOM1] != null, "%s knows its striking parts" % scene_path)
	var material := mesh.surface_get_material(0) as ShaderMaterial
	var wind_ups: PackedVector4Array = material.get_shader_parameter("body_wind_ups")
	var blows: PackedVector4Array = material.get_shader_parameter("body_blows")
	_expect(wind_ups.size() == AttackMotion.Kind.size(), "%s winds up in each way" % scene_path)
	_expect(blows.size() == AttackMotion.Kind.size(), "%s strikes in each way" % scene_path)
	boss.free()


func _place_still_boss(scene_path: String) -> Node:
	var boss := (load(scene_path) as PackedScene).instantiate()
	add_child(boss)
	boss.set_physics_process(false)
	return boss


func _read_strike(body: MeshInstance3D) -> float:
	return body.get_instance_shader_parameter(AttackMotion.STRIKE_PARAMETER)


func _count_triangles(mesh: Mesh) -> int:
	var count := 0
	for surface in mesh.get_surface_count():
		count += mesh.surface_get_arrays(surface)[Mesh.ARRAY_INDEX].size() / 3
	return count


func _expect(condition: bool, description: String) -> void:
	if not condition:
		_failures.append(description)


func _finish() -> void:
	if _failures.is_empty():
		print("TEST_SCULPTED_MODELS OK")
	else:
		push_error("TEST_SCULPTED_MODELS FAILED: " + ", ".join(_failures))
