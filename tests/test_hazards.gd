extends HazardStage

const BAT_DEFINITION := preload("res://data/enemies/shadow_bat.tres")
const CAMERA_SCENE := preload("res://scenes/player/camera_rig.tscn")


func _ready() -> void:
	RunManager.start_run()
	await _check_spikes_hurt_only_who_stays()
	await _check_ice_makes_the_hero_slide()
	await _check_lava_stops_enemies_and_burns_the_hero()
	await _check_mud_slows_walkers()
	await _check_rift_sends_the_hero_once()
	RunManager.abort_run()
	_report("HAZARDS")


func _check_spikes_hurt_only_who_stays() -> void:
	await _open_stage()
	var trap := _place(_hazard("spike_trap"), Vector3.ZERO)
	var skeleton := _place(SKELETON_SCENE, Vector3(1.3, 0.0, 0.0))
	skeleton.set("move_speed", 0.0)
	trap.set("warning_seconds", 0.2)
	trap.set("out_seconds", 0.05)
	trap.set("rest_seconds", 0.0)
	await _wait(5)
	_expect(trap.get_node("DangerCircle").visible, "spikes warn first")
	_hero.position.z = 5.0
	await _wait(12)
	_expect(_hero.get("health") == _hero.get("max_health"), "who leaves in time is safe")
	_expect(_lost_share(skeleton) > 0.2, "spikes hurt enemies")
	skeleton.queue_free()
	_hero.position.z = 0.0
	await _wait(20)
	_expect(float(_hero.get("health")) < float(_hero.get("max_health")), "spikes hurt who stays")


func _check_ice_makes_the_hero_slide() -> void:
	await _open_stage()
	_hero.set("joystick_input", Vector2.RIGHT)
	await _wait(3)
	_hero.set("joystick_input", Vector2.ZERO)
	await _wait(2)
	_expect(_speed_of_hero() < 0.1, "the hero stops at once on firm ground")
	var lake := _place(_hazard("ice_lake"), Vector3.ZERO)
	_hero.set("joystick_input", Vector2.RIGHT)
	await _wait(18)
	_hero.set("joystick_input", Vector2.ZERO)
	await _wait(3)
	_expect(_speed_of_hero() > 1.0, "the hero slides on ice")
	lake.free()
	await _wait(32)
	_expect(_speed_of_hero() < 0.1, "sliding ends")


func _check_lava_stops_enemies_and_burns_the_hero() -> void:
	await _open_stage()
	_place(_hazard("lava_river"), AHEAD)
	var skeleton := _place(SKELETON_SCENE, AHEAD * 1.8)
	skeleton.set("move_speed", 0.0)
	await _wait(1)
	_hero.set("joystick_input", Vector2.UP)
	await _wait(24)
	_expect(float(_hero.get("health")) < float(_hero.get("max_health")), "lava burns the hero")
	_expect(_hero.position.z < AHEAD.z + 0.5, "the hero can wade out of lava")
	_hero.set("joystick_input", Vector2.ZERO)
	_hero.position = Vector3.ZERO
	skeleton.set("move_speed", 12.0)
	await _wait(15)
	_expect(skeleton.position.z < AHEAD.z, "lava stops enemies")


func _check_mud_slows_walkers() -> void:
	await _open_stage()
	_place(_hazard("mud_pool"), Vector3(1.5, 0.0, 0.0))
	var skeleton := _place(SKELETON_SCENE, Vector3(2.5, 0.0, 0.0))
	var bat := load(BAT_DEFINITION.scene_path).instantiate() as Node3D
	bat.set("definition", BAT_DEFINITION)
	_stage.add_child(bat)
	bat.position = Vector3(1.5, 0.0, 0.0)
	await _wait(2)
	_expect(
		skeleton.call("get_walk_speed") < float(skeleton.get("move_speed")), "mud slows walkers"
	)
	_expect(bat.call("get_walk_speed") >= float(bat.get("move_speed")), "mud does not slow flyers")


func _check_rift_sends_the_hero_once() -> void:
	await _open_stage()
	var camera := _place(CAMERA_SCENE, Vector3.ZERO)
	var entry := _hazard("rift_violet").instantiate() as Node3D
	var exit := _hazard("rift_violet").instantiate() as Node3D
	exit.position = Vector3(25.0, 0.0, 8.0)
	_stage.add_child(entry)
	_stage.add_child(exit)
	entry.set("partner_path", entry.get_path_to(exit))
	exit.set("partner_path", exit.get_path_to(entry))
	for rift: Node3D in [entry, exit]:
		rift.set("recharge_seconds", 0.1)
	await _wait(2)
	_expect(_flat_distance(_hero, exit) < 0.1, "a rift sends the hero to its partner")
	_expect(_flat_distance(camera, exit) < 0.5, "the camera goes along")
	await _wait(12)
	_expect(_flat_distance(_hero, exit) < 0.1, "the hero is not sent back at once")
	_hero.position.x += 3.0
	await _wait(2)
	_hero.position.x -= 3.0
	await _wait(2)
	_expect(_flat_distance(_hero, entry) < 0.1, "the rift works again after leaving it")


func _speed_of_hero() -> float:
	return (_hero.get("velocity") as Vector3).length()


func _flat_distance(first: Node3D, second: Node3D) -> float:
	var offset := first.global_position - second.global_position
	return Vector2(offset.x, offset.z).length()
