extends MultiMeshInstance3D
class_name DeathPuffs

const GROUP := &"death_puffs"
const MOST := 24
const SECONDS := 0.32
const HEIGHT := 0.55
const REACH := 200.0
const PICTURE: Mesh = preload("res://assets/drawn/shots/scraps.res")

var _ages: PackedFloat32Array = []
var _places: Array[Transform3D] = []


static func show_at(parent: Node, place: Vector3, size: float) -> void:
	var puffs := parent.get_tree().get_first_node_in_group(GROUP) as DeathPuffs
	if puffs == null or puffs.is_queued_for_deletion():
		puffs = DeathPuffs.new()
		parent.add_child(puffs)
	puffs.add(Vector3(place.x, HEIGHT, place.z), size)


func _init() -> void:
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb = AABB(Vector3.ONE * -REACH, Vector3.ONE * REACH * 2.0)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = PICTURE
	multimesh.instance_count = MOST
	add_to_group(GROUP)
	_show()


func add(place: Vector3, size: float) -> void:
	if _ages.size() >= MOST:
		return
	_ages.append(0.0)
	_places.append(Transform3D(Basis.from_scale(Vector3.ONE * size), place))
	_show()


func _process(delta: float) -> void:
	for index in range(_ages.size() - 1, -1, -1):
		_ages[index] += delta / SECONDS
		if _ages[index] >= 1.0:
			_ages.remove_at(index)
			_places.remove_at(index)
	_show()


func _show() -> void:
	visible = not _ages.is_empty()
	set_process(visible)
	multimesh.visible_instance_count = _ages.size()
	for index in _ages.size():
		multimesh.set_instance_transform(index, _places[index])
		multimesh.set_instance_custom_data(index, Color(_ages[index], 0.0, 0.0))
