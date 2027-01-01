extends RefCounted
class_name MarketOffer

var title: String
var detail: String
var icon: Texture2D
var color: Color = Color.WHITE
var gold: int
var item: EquipmentItem
var needs_bag_space: bool = false
var is_bought: bool = false
var index: int = 0
var hand_over: Callable
