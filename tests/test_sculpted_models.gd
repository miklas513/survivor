extends Node

const CREATURE_BUDGETS: Dictionary[String, int] = {
	"res://scenes/enemies/skeleton.tscn": 1500,
	"res://scenes/enemies/goblin.tscn": 1100,
	"res://scenes/enemies/zombie.tscn": 1300,
	"res://scenes/bosses/forest_king.tscn": 3300,
}
const HEROES: Array[StringName] = [&"mage", &"knight"]
const HERO_BUDGET := 1800
const GEAR_BUDGET := 1650
const SCENERY_BUDGETS: Dictionary[String, int] = {
	"res://scenes/game/pine.tscn": 500,
	"res://scenes/game/oak.tscn": 500,
	"res://scenes/game/dead_tree.tscn": 1200,
	"res://scenes/game/boulder.tscn": 450,
	"res://scenes/game/fallen_log.tscn": 900,
	"res://scenes/hazards/thicket.tscn": 1962,
}
const COVER_PATTERN := "res://assets/models/ground_cover_%d.res"
const COVER_VARIANTS := 4
const COVER_BUDGET := 1250
const COVER_HEIGHT := 0.6
const LARGEST_TEXTURE := 512
const LEAST_SWING := 0.3
const LEAST_WIDTH_SHARE := 0.8
const LEAST_HEIGHT_SHARE := 0.9

var _failures: Array[String] = []


func _ready() -> void:
	for scene_path in CREATURE_BUDGETS:
		_check_creature(scene_path)
	for hero in HEROES:
		_check_hero(hero)
	for scene_path in SCENERY_BUDGETS:
		_check_scenery(scene_path)
	for variant in range(1, COVER_VARIANTS + 1):
		_check_ground_cover(COVER_PATTERN % variant)
	_finish()


func _check_creature(scene_path: String) -> void:
	var creature := (load(scene_path) as PackedScene).instantiate()
	var body := creature.get_node("Body") as MeshInstance3D
	_expect(body.material_override == null, "%s shows its baked material" % scene_path)
	_expect(_count_triangles(body.mesh) <= CREATURE_BUDGETS[scene_path], "%s keeps its budget" % scene_path)
	_check_motion(body.mesh, scene_path)
	_check_material(body.mesh, scene_path)
	_check_fits_collision(creature, body, scene_path)
	creature.free()


func _check_hero(id: StringName) -> void:
	var hero := CharacterCatalog.new().get_definition(id)
	_expect(_count_triangles(hero.model) <= HERO_BUDGET, "%s keeps its budget" % id)
	_expect(_count_triangles(hero.gear) <= GEAR_BUDGET, "gear of %s keeps its budget" % id)
	_check_motion(hero.model, id)
	_check_material(hero.model, id)
	_check_material(hero.gear, "gear of %s" % id)


func _check_motion(mesh: Mesh, subject: String) -> void:
	var arrays := mesh.surface_get_arrays(0)
	var swings: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2]
	var strongest := 0.0
	var weakest := 0.0
	for swing in swings:
		strongest = maxf(strongest, swing.x)
		weakest = minf(weakest, swing.x)
	_expect(strongest > LEAST_SWING and weakest < -LEAST_SWING, "%s swings its limbs in turn" % subject)
	_expect(arrays[Mesh.ARRAY_CUSTOM0] != null, "%s knows its picture and its knees" % subject)


func _check_material(mesh: Mesh, subject: String) -> void:
	for surface in mesh.get_surface_count():
		var material := mesh.surface_get_material(surface) as ShaderMaterial
		_expect(material != null, "%s has a material on surface %d" % [subject, surface])
		if material == null:
			continue
		for map: String in ["color_map", "form_map"]:
			var texture := material.get_shader_parameter(map) as CompressedTexture2D
			_expect(texture != null and texture.get_width() <= LARGEST_TEXTURE, "%s has a small %s" % [subject, map])


func _check_fits_collision(creature: Node, body: MeshInstance3D, scene_path: String) -> void:
	var shape_node := creature.find_children("*", "CollisionShape3D", true, false)[0] as CollisionShape3D
	var capsule := shape_node.shape as CapsuleShape3D
	var room := body.transform * body.mesh.get_aabb()
	_expect(room.size.y >= capsule.height * LEAST_HEIGHT_SHARE, "%s fills the height it is hit in" % scene_path)
	_expect(room.size.x >= capsule.radius * 2.0 * LEAST_WIDTH_SHARE, "%s fills the width it is hit in" % scene_path)


func _check_scenery(scene_path: String) -> void:
	var scenery := (load(scene_path) as PackedScene).instantiate() as MeshInstance3D
	var triangles := _count_triangles(scenery.mesh)
	_expect(triangles > 0 and triangles <= SCENERY_BUDGETS[scene_path], "%s keeps its budget" % scene_path)
	scenery.free()


func _check_ground_cover(path: String) -> void:
	var mesh := load(path) as Mesh
	_expect(_count_triangles(mesh) <= COVER_BUDGET, "%s keeps its budget" % path)
	_expect(mesh.get_aabb().end.y < COVER_HEIGHT, "%s hides no enemy" % path)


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
