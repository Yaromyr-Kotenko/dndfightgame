extends Resource
class_name DiceData

@export_group("Identity")
@export var dice_name: String

@export_group("Roll")
@export_range(0, 99) var min_value: int = 1
@export_range(0, 99) var max_value: int = 1

enum DiceType
{
	PIERCE,
	BLUNT,
	SLASH,
	BLOCK,
	EVADE
}

@export_enum("Pierce", "Blunt", "Slash", "Block", "Evade") var type: int = DiceType.SLASH


func roll(rng: RandomNumberGenerator) -> int:
	return rng.randi_range(mini(min_value, max_value), maxi(min_value, max_value))


func is_attack() -> bool:
	return type == DiceType.PIERCE or type == DiceType.BLUNT or type == DiceType.SLASH
