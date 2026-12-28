extends Pet

const BITE_RANGE := 1.5
const DAMAGE_PER_HERO_LEVEL := 0.08
const LUNGE_LENGTH := 0.55
const LUNGE_DURATION := 0.09
const BITE_COLOR := Color(1.0, 0.95, 0.8, 0.8)
const BITE_HEIGHT := 0.7
const BITE_ARC := 80.0
const BITE_INNER_RATIO := 0.55

var _until_bite: float = 0.0


func _act(delta: float) -> void:
	_until_bite = maxf(0.0, _until_bite - delta)
	var prey := EnemyTargeting.find_nearest(hero, definition.get_reach(level))
	if prey == null:
		_follow_hero(delta)
		return
	_approach(prey.global_position, BITE_RANGE * 0.8, delta)
	if (
		_until_bite <= 0.0
		and _distance_between(global_position, prey.global_position) <= BITE_RANGE
	):
		_bite(prey)


func _bite(prey: Node3D) -> void:
	_until_bite = definition.get_interval(level)
	_idle_time = 0.0
	var direction := prey.global_position - global_position
	rotation.y = atan2(direction.x, direction.z)
	_show_bite()
	prey.call("take_damage", _bite_damage())


func _bite_damage() -> float:
	var growth := 1.0 + DAMAGE_PER_HERO_LEVEL * float(RunManager.level - 1)
	return definition.get_power(level) * growth * float(hero.get("damage_mult"))


func _show_bite() -> void:
	var slash := WeaponEffects.sector(BITE_INNER_RATIO, BITE_ARC, BITE_COLOR)
	slash.position.y = BITE_HEIGHT
	slash.rotation.y = PI
	slash.scale = Vector3.ONE * BITE_RANGE
	add_child(slash)
	var lunge := create_tween()
	lunge.tween_property(_body, "position:z", LUNGE_LENGTH, LUNGE_DURATION)
	lunge.tween_property(_body, "position:z", 0.0, LUNGE_DURATION * 2.0)
