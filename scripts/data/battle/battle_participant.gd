extends RefCounted
class_name BattleParticipant

var data: CharacterData
var hp: int
var stagger: int
var light: int
var speed: int = 0
var defeated: bool = false

var draw_pile: Array[CardData] = []
var hand: Array[CardData] = []
var discard_pile: Array[CardData] = []


func _init(character: CharacterData) -> void:
	data = character
	hp = character.max_hp
	stagger = character.max_stagger
	light = character.max_light
	if character.deck != null:
		draw_pile.assign(character.deck.cards.duplicate())


func begin_round(rng: RandomNumberGenerator, draw_count: int, light_gain: int) -> void:
	light = mini(data.max_light, light + light_gain)
	speed = rng.randi_range(1, 6)
	draw_cards(draw_count, rng)


func draw_cards(count: int, rng: RandomNumberGenerator) -> void:
	for number in range(count):
		if hand.size() >= 12:
			return
		if draw_pile.is_empty():
			reshuffle_discard(rng)
		if draw_pile.is_empty():
			return
		hand.append(draw_pile.pop_back())


func take_card(card_index: int) -> CardData:
	if card_index < 0 or card_index >= hand.size():
		return null
	var card := hand[card_index]
	if card.cost > light:
		return null
	hand.remove_at(card_index)
	light -= card.cost
	return card


func discard_card(card: CardData) -> void:
	if card != null:
		discard_pile.append(card)


func take_damage(amount: int) -> void:
	var damage := maxi(0, amount)
	hp = maxi(0, hp - damage)
	stagger = maxi(0, stagger - damage)
	defeated = hp == 0


func reshuffle_discard(rng: RandomNumberGenerator) -> void:
	draw_pile.assign(discard_pile)
	discard_pile.clear()
	for index in range(draw_pile.size() - 1, 0, -1):
		var other_index := rng.randi_range(0, index)
		var temporary := draw_pile[index]
		draw_pile[index] = draw_pile[other_index]
		draw_pile[other_index] = temporary
