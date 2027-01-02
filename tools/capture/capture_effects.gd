extends "res://tools/capture/capture_run.gd"

const TELEGRAPHS := preload("res://scripts/bosses/boss_telegraphs.gd")
const AGES: Array[float] = [0.08, 0.25, 0.42, 0.6, 0.76, 0.92]
const SPIKES: Array[String] = ["boss_spike", "ice_spike", "hydra_fang", "tomb_stake", "hell_stake"]
const MATERIALS: Array[String] = ["wood", "stone", "ore", "crystal", "herbs", "leather"]
const POISON := Color(0.45, 0.95, 0.25, 0.6)
const DANGER := Color("#ff5a2e")
const LOOT_COLOR := Color(1.0, 0.65, 0.2)


func _shoot_blasts(hero_id: String) -> void:
	_start(hero_id, false)
	for index in AGES.size():
		var left := index * 3.9 - 9.8
		var fire := WeaponEffects.blast(Vector3.ZERO, 1.8, Color(0.95, 0.3, 0.42, 0.6))
		_freeze(fire, Vector3(left, 0.5, -5.0), 1.8, AGES[index])
		var danger := WeaponEffects.blast(Vector3.ZERO, 1.8, DANGER)
		danger.look = Blast.LOOK
		_freeze(danger, Vector3(left, 0.5, -0.8), 1.8, AGES[index])
		var slash := WeaponEffects.sector(0.45, 130.0, Color(0.88, 0.95, 1.0, 0.9))
		_freeze(slash, Vector3(left, 0.1, 4.6), 2.2, AGES[index])
	await _snap("blasts")
	await _stop()


func _shoot_waves(hero_id: String) -> void:
	_start(hero_id, false)
	for index in 3:
		var left := index * 8.0 - 8.0
		var age := AGES[index * 2]
		_freeze(WeaponEffects.sector(0.3, 360.0, POISON), Vector3(left, 0.1, -2.5), 3.4, age)
		var storm := WeaponEffects.lightning(
			PackedVector3Array([Vector3(-3, 0, 0), Vector3(0, 0, -1), Vector3(3, 0, 0.5)]),
			Color(0.62, 0.86, 1.0) if index < 2 else Color(1.0, 0.86, 0.35)
		)
		_freeze(storm, Vector3(left, 0.6, 2.6), 1.0, age)
		var titan := WeaponEffects.sector(0.45, 360.0, Color(1.0, 0.8, 0.3, 0.95))
		titan.look = WeaponEffects.SLASH_MATERIAL
		_freeze(titan, Vector3(left, 0.1, 5.6), 2.2, age)
	await _snap("waves")
	await _stop()


func _shoot_things(hero_id: String) -> void:
	_start(hero_id, false)
	for index in SPIKES.size():
		_show_mesh("props/" + SPIKES[index], Vector3(index * 1.5 - 9.0, 0.0, -3.0))
		_show_mesh("props/" + SPIKES[index], Vector3(index * 1.5 - 8.6, 0.0, -4.5))
	for index in MATERIALS.size():
		_show_mesh("shots/material_" + MATERIALS[index], Vector3(index * 1.3 - 9.0, 0.55, 1.5))
	for index in 6:
		_show_mesh("shots/xp_star", Vector3(index * 0.9 - 9.0, 0.55, 3.0 + index % 2))
	_show_mesh("shots/xp_star_rare", Vector3(-3.0, 0.55, 3.2)).scale *= 1.5
	_show_mesh("shots/health_bottle", Vector3(-1.5, 0.55, 3.2))
	var chest := _show_mesh("props/treasure_chest", Vector3(3.5, 0.0, 3.4))
	var lid := _show_mesh("shots/chest_lid", Vector3(3.5, 0.0, 3.4))
	lid.set_instance_shader_parameter(&"progress", 1.0)
	chest.name = "Chest"
	var marks := TELEGRAPHS.new()
	_game.add_child(marks)
	var here := _hero.global_position
	marks.add_line(here + Vector3(2.0, 0.0, -1.5), Vector3(8.0, 0.0, -2.0), DANGER, 1.0)
	marks.add_summon_circle(here + Vector3(8.0, 0.0, 2.6), 1.6, 1.0)
	var loot := (load("res://scenes/equipment/loot_drop.tscn") as PackedScene).instantiate()
	loot.icon = load("res://assets/icons/goals/goal_shrine.webp")
	loot.color = LOOT_COLOR
	_game.add_child(loot)
	loot.fall(here + Vector3(6.0, 0.0, -5.5), _hero, 0.0)
	await _advance(20)
	for mark in get_tree().get_nodes_in_group("danger_zones"):
		mark.set_instance_shader_parameter(&"progress", MARK_PROGRESS)
	await _snap("things")
	await _stop()


func _shoot_ultras(hero_id: String) -> void:
	_start(hero_id, false)
	var index := 0
	for folder: String in ["res://scenes/weapons/", "res://scenes/weapons/ultra/"]:
		var left := -10.0
		for file in ResourceLoader.list_directory(folder):
			var scene := (load(folder + file) as PackedScene) if file.ends_with(".tscn") else null
			if scene == null:
				continue
			var shot := scene.instantiate() as Node3D
			if not shot.has_node("Mesh"):
				shot.free()
				continue
			shot.process_mode = Node.PROCESS_MODE_DISABLED
			_game.add_child(shot)
			shot.global_position = _hero.global_position + Vector3(left, 0.8, index * 5.0 - 3.5)
			shot.rotation.y = -PI * 0.5 if int(left) % 2 == 0 else PI * 0.35
			left += 2.8
		index += 1
	await _snap("ultras")
	await _stop()


func _show_mesh(path: String, offset: Vector3) -> MeshInstance3D:
	var body := MeshInstance3D.new()
	body.mesh = load("res://assets/drawn/%s.res" % path)
	_game.add_child(body)
	body.global_position = _hero.global_position + offset
	return body


func _freeze(effect: FadingEffect, offset: Vector3, size: float, age: float) -> void:
	var body := MeshInstance3D.new()
	body.mesh = effect.mesh
	var look := effect.look.duplicate() as ShaderMaterial
	look.set_shader_parameter(&"color", effect.color)
	look.set_shader_parameter(&"age", age)
	body.material_override = look
	_game.add_child(body)
	body.global_position = _hero.global_position + offset
	body.scale = Vector3.ONE * size
	effect.free()


func _shoot_candles(hero_id: String) -> void:
	_start(hero_id, false)
	for place: Vector3 in [Vector3(-7.0, 0.0, 1.0), Vector3(1.5, 0.0, 4.0)]:
		for scene: String in ["castle_remains", "mine_lamp"]:
			var light := (load("res://scenes/game/%s.tscn" % scene) as PackedScene).instantiate() as Node3D
			_game.add_child(light)
			light.global_position = _hero.global_position + place
			place.x += 4.5
	await _snap("candles")
	await _stop()
