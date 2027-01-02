extends Node

const OUTPUT := "res://out/"
const MAP_PATTERN := "res://data/maps/%s.tres"
const GAME_SCENE := "res://scenes/game/game.tscn"
const ACTIONS: Array[StringName] = [&"move_left", &"move_right", &"move_up", &"move_down"]
const FRAMES_PER_SECOND := 30
const FEAR_RANGE := 7.0
const CIRCLE_SECONDS := 9.0
const WEAPON_LEVELS := 3
const PICTURE_QUALITY := 0.85

var _options := {
	"map": "cursed_forest", "hero": "mage", "seconds": "60", "seed": "1", "film_from": "-1", "health": "0", "weapons": ""
}
var _game: Node = null
var _hero: Node3D = null
var _picture := 0
var _lost := 0.0
var _last_health := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	DirAccess.make_dir_absolute(OUTPUT)
	SaveManager.save_path = "user://play_bot_%d.cfg" % OS.get_process_id()
	SaveManager.reset_progress()
	for wish in OS.get_cmdline_user_args():
		_options[wish.get_slice("=", 0)] = wish.get_slice("=", 1)
	_start()
	var frames := int(_options.seconds) * FRAMES_PER_SECOND
	var film_from := int(_options.film_from) * FRAMES_PER_SECOND
	get_viewport().disable_3d = film_from > 0
	for frame in frames:
		_steer(float(frame) / FRAMES_PER_SECOND)
		await get_tree().process_frame
		_choose_upgrade()
		if not is_instance_valid(_hero) or not _hero.is_alive():
			break
		_count_losses()
		if film_from >= 0 and frame >= film_from and frame % 2 == 0:
			await _film()
	_report()
	get_tree().quit()


func _start() -> void:
	SaveManager.unlock_character(StringName(_options.hero))
	SaveManager.set_selected_character(StringName(_options.hero))
	seed(int(_options.seed))
	RunManager.map = load(MAP_PATTERN % _options.map)
	_game = (load(GAME_SCENE) as PackedScene).instantiate()
	add_child(_game)
	_game.process_mode = Node.PROCESS_MODE_PAUSABLE
	_hero = get_tree().get_first_node_in_group("player")
	if float(_options.health) > 0.0:
		_hero.max_health = float(_options.health)
		_hero.health = _hero.max_health
	for weapon in String(_options.weapons).split(",", false):
		for level in WEAPON_LEVELS:
			_game.get_node("UpgradeSystem").call("grant", StringName(weapon))
	_last_health = _hero.health


func _steer(seconds: float) -> void:
	if not is_instance_valid(_hero):
		return
	var turn := seconds / CIRCLE_SECONDS * TAU
	var wish := Vector2(cos(turn), sin(turn))
	for enemy: Node3D in get_tree().get_nodes_in_group("enemies"):
		var away := _hero.global_position - enemy.global_position
		var distance := Vector2(away.x, away.z).length()
		if distance < FEAR_RANGE and distance > 0.01:
			wish += Vector2(away.x, away.z) / distance * (1.0 - distance / FEAR_RANGE)
	wish = wish.normalized()
	var strengths: Array[float] = [-wish.x, wish.x, -wish.y, wish.y]
	for index in ACTIONS.size():
		if strengths[index] > 0.05:
			Input.action_press(ACTIONS[index], strengths[index])
		else:
			Input.action_release(ACTIONS[index])


func _choose_upgrade() -> void:
	if not RunManager.level_up_active:
		return
	var screen := _game.get_node("LevelUpScreen")
	screen.call("_on_card_pressed", 0)


func _count_losses() -> void:
	_lost += maxf(0.0, _last_health - _hero.health)
	_last_health = _hero.health


func _film() -> void:
	get_viewport().disable_3d = false
	await RenderingServer.frame_post_draw
	var path := OUTPUT + "%04d.jpg" % _picture
	get_viewport().get_texture().get_image().save_jpg(path, PICTURE_QUALITY)
	_picture += 1


func _report() -> void:
	print(
		"BOT %s seed %s: %d s, %d kills, level %d, lost %d health"
		% [_options.map, _options.seed, int(RunManager.elapsed), RunManager.kills, RunManager.level, _lost]
	)
