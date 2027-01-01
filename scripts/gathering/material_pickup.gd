extends MagnetPickup
class_name MaterialPickup

const SCENE_PATH := "res://scenes/gathering/material_pickup.tscn"
const DROP_HEIGHT := 0.55

var definition: CraftingMaterialDefinition
var amount: int = 1


static func drop(
	source: Node3D, offset: Vector3, material: CraftingMaterialDefinition, base_amount: int
) -> void:
	var pickup := (load(SCENE_PATH) as PackedScene).instantiate() as MaterialPickup
	pickup.definition = material
	pickup.amount = maxi(1, roundi(base_amount * RunManager.difficulty.material_mult))
	source.get_parent().add_child(pickup)
	var place := source.global_position + offset
	pickup.global_position = Vector3(place.x, DROP_HEIGHT, place.z)


func _ready() -> void:
	super()
	_mesh.mesh = definition.pickup_mesh
	_mesh.scale = Vector3.ONE * definition.pickup_scale


func collect() -> void:
	AudioManager.play_sfx(&"xp_pickup", -4.0, 0.06)
	get_tree().call_group(MaterialPouch.GROUP, "gather", definition.id, amount)
	queue_free()


func _current_magnet_radius() -> float:
	return _magnet_radius_with_upgrades()
