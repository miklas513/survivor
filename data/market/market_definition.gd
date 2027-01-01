extends Resource
class_name MarketDefinition

@export var gear_offers: int = 0
@export var rune_offers: int = 0
@export var bundle_offers: int = 0
@export var rarity_weights: Dictionary[StringName, float] = {}
@export var rarity_prices: Dictionary[StringName, int] = {}
@export var tier_weights: Dictionary[int, float] = {}
@export var tier_prices: Dictionary[int, int] = {}
@export var exchange_loss: int = 2
