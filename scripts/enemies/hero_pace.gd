extends RefCounted
class_name HeroPace


static func get_run_growth(hero: Node) -> float:
	return _call_growth(hero, &"get_run_speed_growth")


static func get_full_growth(hero: Node) -> float:
	return _call_growth(hero, &"get_speed_growth")


static func _call_growth(hero: Node, method: StringName) -> float:
	if not is_instance_valid(hero) or not hero.has_method(method):
		return 1.0
	return hero.call(method)
