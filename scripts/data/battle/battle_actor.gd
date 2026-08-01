extends RefCounted
class_name BattleActor

var data: CharacterData

var hp: int
var light: int
var max_speed: int = 6

var draw_pile: Array[CardData] = []
var hand: Array[CardData] = []
var discard_pile: Array[CardData] = []

var statuses: Array = []

var speed_dice: Array = []

enum Team {
	PLAYERS,
	ENEMIES
}

var team: Team

func _init(character: CharacterData) -> void:
	data = character
	#team = character.team

	hp = character.max_hp
	light = character.max_light

	draw_pile = character.deck.cards.duplicate(true)
