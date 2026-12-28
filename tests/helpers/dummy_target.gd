extends StaticBody3D

var health: float = 30.0
var hits: int = 0
var burn_count: int = 0
var poison_count: int = 0
var chill_count: int = 0


func _ready() -> void:
	add_to_group("enemies")
	if collision_layer == 0:
		collision_layer = 4


func take_damage(amount: float) -> void:
	hits += 1
	health = maxf(0.0, health - amount)
	if health <= 0.0:
		print("TARGET destroyed after ", hits, " hits")


func apply_burn(_dps: float, _duration: float) -> void:
	burn_count += 1


func apply_poison(_dps: float, _duration: float) -> void:
	poison_count += 1


func apply_chill(stacks: int) -> void:
	chill_count += stacks


func is_alive() -> bool:
	return health > 0.0
