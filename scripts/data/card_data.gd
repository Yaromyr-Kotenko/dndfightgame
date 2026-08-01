extends Resource
class_name CardData

@export_group("Identity")
@export var id: String
@export var card_name: String
@export_multiline var description: String

@export_group("Play rules")
@export_range(0, 10) var cost: int = 1
## Optional initiative bonus applied to the selected speed die.
@export var speed: int = 0
## Inspector values: Enemy = 0, Ally = 1, Self = 2.
@export_enum("Enemy", "Ally", "Self") var target_rule: int = 0

@export_group("Dice sequence")
@export var dice: Array[DiceData] = []


func has_attack_die() -> bool:
	for die in dice:
		if die != null and die.is_attack():
			return true
	return false
