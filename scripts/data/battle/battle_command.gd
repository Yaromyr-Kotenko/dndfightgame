extends RefCounted
class_name BattleCommand

var actor: BattleParticipant
var target: BattleParticipant
var card: CardData
var resolved: bool = false


func _init(source: BattleParticipant, victim: BattleParticipant, selected_card: CardData) -> void:
	actor = source
	target = victim
	card = selected_card


func initiative() -> int:
	return actor.speed + card.speed


func is_clash_with(other: BattleCommand) -> bool:
	return actor == other.target and target == other.actor
