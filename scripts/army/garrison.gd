extends Node3D
class_name Garrison

const POST_GROUP := &"muster_places"

var _soldiers: Array[Soldier] = []


func _ready() -> void:
	_station(Army.new())
	_follow_waves.call_deferred()


func _station(army: Army) -> void:
	var posts: Array[Node] = get_tree().get_nodes_in_group(POST_GROUP)
	for troop in army.troops:
		for number in army.get_count(troop):
			var post := _take_post(posts, troop.first_post)
			if post == null:
				push_error("Garrison: no post is left for %s %d" % [troop.id, number + 1])
				return
			var soldier := create_soldier(troop, army.get_level(), post.global_position)
			add_child(soldier)
			_soldiers.append(soldier)


static func create_soldier(troop: TroopDefinition, level: int, post: Vector3) -> Soldier:
	var scene := load(troop.scene_path) as PackedScene
	var soldier := scene.instantiate() as Soldier
	soldier.enlist(troop, level, post)
	return soldier


func _take_post(posts: Array[Node], first: int) -> Node3D:
	for step in posts.size():
		var index := (first + step) % posts.size()
		var post := posts[index] as Node3D
		if post != null:
			posts[index] = null
			return post
	return null


func _follow_waves() -> void:
	var waves := get_tree().get_first_node_in_group("wave_manager")
	if waves != null:
		waves.connect("rest_started", _gather)


func _gather() -> void:
	for soldier in _soldiers:
		soldier.restore()
