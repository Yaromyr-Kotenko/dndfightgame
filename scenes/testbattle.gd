extends Node2D

@export var character: CharacterData

func _ready():
	print(character.character_name)

	for card in character.deck.cards:
		print(card.card_name)

		for dice in card.dice:
			print(dice.type, dice.min_value, dice.max_value)
