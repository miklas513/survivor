extends HazardStage

const BOSS_SCENE := preload("res://scenes/bosses/forest_king.tscn")
const BOLT_SCENE := preload("res://scenes/weapons/magic_bolt.tscn")
const EndlessMap := preload("res://scripts/game/endless_map.gd")


func _ready() -> void:
	RunManager.start_run()
	await _check_shots_break_a_thicket()
	await _check_dash_breaks_a_thicket()
	await _check_boss_charge_breaks_a_wall()
	await _check_broken_obstacles_return_with_the_tile()
	await _check_barrel_warns_then_hurts_everyone()
	await _check_collapsing_wall_spares_the_hero()
	RunManager.abort_run()
	_report("BREAKABLES")


func _check_shots_break_a_thicket() -> void:
	await _open_stage()
	var thicket: Breakable = _place(_hazard("thicket"), AHEAD)
	thicket.hits = 2
	thicket.restore()
	thicket.xp_value = 7
	await _wait(2)
	_expect(not _is_free(thicket), "a thicket is solid")
	for shot in 2:
		_expect(not thicket.is_broken(), "a thicket survives %d shots" % shot)
		var bolt := _place(BOLT_SCENE, Vector3.UP)
		bolt.call("setup", Vector3.FORWARD, 1.0)
		await _wait(12)
	_expect(thicket.is_broken() and not thicket.visible, "shots break a thicket")
	_expect(_find_crystal_value() == 7, "a broken thicket drops XP")
	_expect(not _is_free(thicket), "nothing is placed where a thicket grows back")
	_hero.set("joystick_input", Vector2.UP)
	await _wait(35)
	_expect(_hero.position.z < AHEAD.z, "the way through a broken thicket is open")


func _check_dash_breaks_a_thicket() -> void:
	await _open_stage()
	var thicket: Breakable = _place(_hazard("thicket"), AHEAD * 0.6)
	await _wait(1)
	_hero.set("joystick_input", Vector2.UP)
	_hero.call("try_dash")
	await _wait(8)
	_expect(thicket.is_broken(), "a dash breaks a thicket")


func _check_boss_charge_breaks_a_wall() -> void:
	await _open_stage()
	var wall: Breakable = _place(_hazard("cracked_wall"), AHEAD)
	var boss := _place(BOSS_SCENE, AHEAD * 2.0)
	boss.set("charge_telegraph", 0.02)
	boss.call("force_attack", &"charge")
	await _wait(35)
	_expect(wall.is_broken(), "a charging boss breaks a cracked wall")


func _check_broken_obstacles_return_with_the_tile() -> void:
	await _open_stage()
	var map := EndlessMap.new()
	for part: String in ["Ground", "Props"]:
		var container := Node3D.new()
		container.name = part
		map.add_child(container)
	var pillar := _hazard("ice_pillar").instantiate() as Breakable
	map.get_node("Props").add_child(pillar)
	map.focus = _hero
	_stage.add_child(map)
	await _wait(2)
	pillar.smash()
	_hero.position.x += 35.0
	await _wait(3)
	_expect(pillar.is_broken(), "a broken pillar stays broken in its tile")
	_hero.position.x += 10.0
	await _wait(3)
	_expect(not pillar.is_broken() and pillar.visible, "a pillar returns after its tile moved")
	_expect(not _is_free(pillar), "a returned pillar is solid")


func _check_barrel_warns_then_hurts_everyone() -> void:
	await _open_stage()
	var barrel := _place(_hazard("explosive_barrel"), AHEAD)
	var neighbour: Breakable = _place(_hazard("ice_pillar"), AHEAD * 2.0)
	neighbour.hits = 1
	neighbour.restore()
	var skeleton := _place(SKELETON_SCENE, AHEAD * 1.8)
	skeleton.set("move_speed", 0.0)
	barrel.set("fuse_seconds", 0.3)
	barrel.call("take_hit")
	await _wait(10)
	var life: float = _hero.get("health")
	_expect(barrel.get_node("DangerCircle").visible, "a burning barrel shows its blast")
	_check_circle_spares_its_object("explosive_barrel")
	_check_circle_spares_its_object("spore_pod")
	_check_circle_spares_its_object("cracked_wall")
	_expect(is_equal_approx(life, _hero.get("max_health")), "the fuse gives time to leave")
	await _wait(14)
	_expect(float(_hero.get("health")) < life, "the blast hurts the hero")
	_expect(_lost_share(skeleton) > 0.5, "the blast hurts enemies")
	_expect(neighbour.is_broken(), "the blast breaks what stands next to it")


func _check_circle_spares_its_object(hazard: String) -> void:
	var source := _place(_hazard(hazard), AHEAD * 6.0)
	var circle: DangerCircle = source.get_node("DangerCircle")
	var box := circle.object_size
	var body: AABB = (source as MeshInstance3D).get_aabb()
	var radius: float = source.get_node("Blast").get("radius")
	_expect(box.y >= body.end.y * 0.8, "the blast circle of %s keeps its object clear" % hazard)
	_expect(is_equal_approx(circle.scale.x, radius), "the circle of %s shows its reach" % hazard)
	source.free()


func _check_collapsing_wall_spares_the_hero() -> void:
	await _open_stage()
	var wall: Breakable = _place(_hazard("cracked_wall"), AHEAD)
	var skeleton := _place(SKELETON_SCENE, AHEAD * 1.8)
	skeleton.set("move_speed", 0.0)
	wall.set("fuse_seconds", 0.05)
	wall.smash()
	await _wait(8)
	_expect(_lost_share(skeleton) > 0.3, "a falling wall hurts enemies")
	_expect(_hero.get("health") == _hero.get("max_health"), "a falling wall spares the hero")


func _find_crystal_value() -> int:
	for child in _stage.get_children():
		if child.get("is_rare") != null:
			return child.get("value")
	return int(RunManager.xp)
