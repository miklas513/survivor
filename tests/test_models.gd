extends Node

const PROJECTILES: Array[String] = [
	"blade_star",
	"dagger",
	"axe",
	"fireball",
	"magic_bolt",
	"ice_shard",
	"nature_orb",
	"soul_skull",
	"meteor",
	"xp_star",
	"health_bottle"
]
const MODEL_PATTERN := "res://assets/drawn/shots/%s.res"
const PROJECTILE_BUDGET := 350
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
const COVER_PATTERN := "res://assets/drawn/covers/%s_%d.res"
const COVERS: Array[String] = [
	"forest", "castle", "shadow", "mine", "ice", "swamp", "desert", "inferno"
]
const COVER_VARIANTS := 4
const COVER_BUDGET := 1550
const COVER_HEIGHT := 0.75
const TRAP_SCENE := "res://scenes/hazards/spike_trap.tscn"
const TRAP_BLAST := 1.8
const RIVER_SCENE := "res://scenes/hazards/lava_river.tscn"
const LAVA_HALF_WIDTH := "const float LAVA_HALF_WIDTH = "
const HIGHEST_BANK := 0.6
const CHARGE_SCENE := "res://scenes/events/charge_circle.tscn"
const BOSSES: Array[String] = [
	"res://scenes/bosses/hydra.tscn",
	"res://scenes/bosses/forest_king.tscn",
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
	for hero in CharacterCatalog.new().get_definitions():
		_check_headwear(hero)
	for projectile in PROJECTILES:
		_check_projectile(MODEL_PATTERN % projectile)
	await _check_health_bar()
	for scene_path in SCENERY_BUDGETS:
		_check_scenery(scene_path)
	for cover in COVERS:
		for variant in range(1, COVER_VARIANTS + 1):
			_check_ground_cover(COVER_PATTERN % [cover, variant])
	_check_spike_trap()
	_check_lava_river()
	_check_charge_circle()
	_check_sector_reach()
	for boss in BOSSES:
		_check_boss_strikes(boss)
	_check_strike_kinds()
	await _check_interrupted_strike()
	_expect(_settled_bosses == BOSSES.size(), "every boss was watched until it came to rest")
	_finish()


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


func _check_projectile(path: String) -> void:
	var mesh := load(path) as Mesh
	_expect(_count_triangles(mesh) <= PROJECTILE_BUDGET, "%s keeps its budget" % path)
	_expect(mesh.has_meta(HeroOutfit.DRAWN), "%s is drawn" % path)


func _check_health_bar() -> void:
	var enemy := (load("res://scenes/enemies/skeleton.tscn") as PackedScene).instantiate()
	add_child(enemy)
	await get_tree().process_frame
	var bar := enemy.get_node("HealthBar") as Node3D
	_expect(not bar.visible, "an unhurt enemy shows no health bar")
	enemy.take_damage(1.0)
	_expect(bar.visible, "a hurt enemy shows its health bar")
	enemy.free()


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
	var mesh := plate.mesh as ArrayMesh
	var is_drawn := mesh.has_meta(HeroOutfit.DRAWN)
	var room := plate.transform * (mesh.custom_aabb if is_drawn else mesh.get_aabb())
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
		print("TEST_MODELS OK")
	else:
		push_error("TEST_MODELS FAILED: " + ", ".join(_failures))
