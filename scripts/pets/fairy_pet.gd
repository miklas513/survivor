extends Pet

const GLOW_COLOR := Color(0.55, 1.0, 0.5, 0.55)
const GLOW_RADIUS := 1.1
const GLOW_HEIGHT := 0.12
const GLOW_DURATION := 0.6
const RING_INNER_RATIO := 0.45
const FULL_CIRCLE := 360.0

var _until_heal: float = 0.0


func _act(delta: float) -> void:
	_follow_hero(delta)
	_until_heal = maxf(0.0, _until_heal - delta)
	if _until_heal <= 0.0 and _is_hero_hurt():
		_until_heal = definition.get_interval(level)
		hero.call("heal", definition.get_power(level))
		_show_glow()


func _is_hero_hurt() -> bool:
	var health := float(hero.get("health"))
	return health > 0.0 and health < float(hero.get("max_health"))


func _show_glow() -> void:
	var glow := WeaponEffects.sector(RING_INNER_RATIO, FULL_CIRCLE, GLOW_COLOR)
	glow.position.y = GLOW_HEIGHT
	glow.scale = Vector3.ONE * GLOW_RADIUS
	glow.grow_from = 0.4
	glow.duration = GLOW_DURATION
	hero.add_child(glow)
