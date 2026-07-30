extends Resource
class_name DiceData

@export var dice_name : String
@export var min_value : int 
@export var max_value : int 

enum DiceType
{
	PIERCE,
	BLUNT,
	SLASH,
	BLOCK,
	EVADE
}

@export var type : DiceType
