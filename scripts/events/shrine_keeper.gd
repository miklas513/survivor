extends Node3D

const SHRINE_SCENE := preload("res://scenes/events/shrine.tscn")
const SHRINE_DIRECTORY := "res://data/shrines"
const MAX_SHRINES := 2
const FORGET_DISTANCE := 60.0
const ABANDONED_DISTANCE := 28.0
const GOAL := preload("res://data/goals/shrine.tres")

@export var first_shrine_seconds: float = 45.0
@export var shrine_interval: float = 70.0
@export var distance_min: float = 14.0
@export var distance_max: float = 22.0

var _until_next: float = 0.0
var _definitions: Array[ShrineDefinition] = []
var _boosts: Array[TimedBoost] = []


func _ready() -> void:
	_until_next = first_shrine_seconds
	_definitions.assign(ResourceDirectory.load_of_type(SHRINE_DIRECTORY, ShrineDefinition))


func _physics_process(delta: float) -> void:
	if not RunManager.run_active:
		return
	_end_old_boosts(delta)
	_forget_distant_shrines()
	_until_next -= delta
	if _until_next > 0.0:
		return
	_until_next = shrine_interval
	if get_child_count() >= MAX_SHRINES:
		_give_up_farthest_shrine()
	if get_child_count() < MAX_SHRINES:
		spawn_shrine(_definitions.pick_random())


func spawn_shrine(definition: ShrineDefinition) -> Shrine:
	var hero := _get_hero()
	if hero == null:
		return null
	var shrine := SHRINE_SCENE.instantiate() as Shrine
	shrine.definition = definition
	shrine.position = EventPlace.find_near(hero, distance_min, distance_max)
	shrine.claimed.connect(_on_claimed)
	add_child(shrine)
	GoalGuide.introduce(get_tree(), GOAL)
	return shrine


func _on_claimed(definition: ShrineDefinition) -> void:
	var hero := _get_hero()
	match definition.effect:
		ShrineDefinition.EFFECT_HEAL:
			hero.call("heal", float(hero.get("max_health")) * definition.amount)
		ShrineDefinition.EFFECT_XP:
			RunManager.add_level_share(definition.amount)
		ShrineDefinition.EFFECT_GOLD:
			RunManager.add_bonus_gold(int(definition.amount))
		ShrineDefinition.EFFECT_BOOST:
			_boosts.append(TimedBoost.new(hero, definition))
		_:
			push_error("ShrineKeeper: unknown effect '%s'" % definition.effect)
	get_tree().call_group(
		"announcements",
		"announce",
		definition.icon,
		definition.display_name,
		definition.description
	)


func _end_old_boosts(delta: float) -> void:
	for boost in _boosts:
		boost.tick(delta)
	_boosts = _boosts.filter(func(boost: TimedBoost) -> bool: return boost.is_active())


func _forget_distant_shrines() -> void:
	var hero := _get_hero()
	for shrine: Node3D in get_children():
		if hero != null and shrine.position.distance_to(hero.global_position) > FORGET_DISTANCE:
			shrine.free()


func _give_up_farthest_shrine() -> void:
	var here := _get_hero().global_position
	var farthest := get_child(0) as Node3D
	for shrine: Node3D in get_children():
		if shrine.position.distance_to(here) > farthest.position.distance_to(here):
			farthest = shrine
	if farthest.position.distance_to(here) > ABANDONED_DISTANCE:
		farthest.free()


func _get_hero() -> Node3D:
	return get_tree().get_first_node_in_group("player") as Node3D
