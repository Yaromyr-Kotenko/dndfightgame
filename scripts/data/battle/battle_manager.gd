extends Node
class_name BattleManager

signal battle_changed()
signal message_logged(text: String)
signal battle_finished(winner: int)

enum Phase { SETUP, PLANNING, FINISHED }

var phase: Phase = Phase.SETUP
var round: int = 0
var encounter: EncounterData
var participants: Array[BattleParticipant] = []
var commands: Array[BattleCommand] = []
var log: Array[String] = []

var _rng := RandomNumberGenerator.new()


func start_encounter(setup: EncounterData) -> void:
	encounter = setup
	participants.clear()
	commands.clear()
	log.clear()
	round = 0
	phase = Phase.SETUP
	_rng.randomize()
	for character in encounter.characters:
		if character != null:
			participants.append(BattleParticipant.new(character))
	_start_round(true)


func get_participants(team: int) -> Array[BattleParticipant]:
	var result: Array[BattleParticipant] = []
	for participant in participants:
		if not participant.defeated and participant.data.team == team:
			result.append(participant)
	return result


func plan_card(actor: BattleParticipant, target: BattleParticipant, card_index: int) -> bool:
	if phase != Phase.PLANNING or actor == null or target == null or actor.defeated or _has_command(actor):
		return false
	if card_index < 0 or card_index >= actor.hand.size():
		return false
	var card := actor.hand[card_index]
	if not _is_valid_target(actor, target, card):
		return false
	card = actor.take_card(card_index)
	if card == null:
		return false
	commands.append(BattleCommand.new(actor, target, card))
	_add_log("%s prepares %s." % [actor.data.character_name, card.card_name])
	battle_changed.emit()
	return true


func plan_enemy_actions() -> void:
	if phase != Phase.PLANNING:
		return
	var players := get_participants(CharacterData.Team.PLAYERS)
	for enemy in get_participants(CharacterData.Team.ENEMIES):
		if players.is_empty() or enemy.hand.is_empty() or _has_command(enemy):
			continue
		plan_card(enemy, players[0], 0)


func resolve_round() -> void:
	if phase != Phase.PLANNING:
		return
	commands.sort_custom(func(left: BattleCommand, right: BattleCommand) -> bool: return left.initiative() > right.initiative())
	for command in commands:
		if command.resolved or command.actor.defeated or command.target.defeated:
			_finish_command(command)
			continue
		var clash := _find_clash(command)
		if clash != null:
			_resolve_clash(command, clash)
			_finish_command(clash)
		else:
			_resolve_direct(command)
		_finish_command(command)
		if _check_winner():
			battle_changed.emit()
			return
	_start_round(false)


func _start_round(first_round: bool) -> void:
	round += 1
	commands.clear()
	for participant in participants:
		if not participant.defeated:
			var draw_count := encounter.starting_hand_size if first_round else 1
			participant.begin_round(_rng, draw_count, encounter.light_per_round)
	phase = Phase.PLANNING
	_add_log("Round %d begins." % round)
	battle_changed.emit()


func _resolve_direct(command: BattleCommand) -> void:
	for die in command.card.dice:
		if die == null or not die.is_attack() or command.target.defeated:
			continue
		var damage : int = die.roll(_rng)
		command.target.take_damage(damage)
		_add_log("%s hits %s for %d." % [command.actor.data.character_name, command.target.data.character_name, damage])


func _resolve_clash(first: BattleCommand, second: BattleCommand) -> void:
	var first_die: DiceData = first.card.dice[0] if not first.card.dice.is_empty() else null
	var second_die: DiceData = second.card.dice[0] if not second.card.dice.is_empty() else null
	if first_die == null or second_die == null:
		return
	var first_roll: int = first_die.roll(_rng)
	var second_roll: int = second_die.roll(_rng)
	if first_roll == second_roll:
		_add_log("%s and %s tie their clash." % [first.actor.data.character_name, second.actor.data.character_name])
		return
	var winner := first if first_roll > second_roll else second
	var winner_die := first_die if winner == first else second_die
	var loser := second if winner == first else first
	var loser_die := second_die if winner == first else first_die
	if winner_die.is_attack() and loser_die.is_attack():
		var damage: int = absi(first_roll - second_roll)
		loser.actor.take_damage(damage)
		_add_log("%s wins the clash for %d damage." % [winner.actor.data.character_name, damage])
	else:
		_add_log("%s wins the clash." % winner.actor.data.character_name)


func _finish_command(command: BattleCommand) -> void:
	if command.resolved:
		return
	command.resolved = true
	command.actor.discard_card(command.card)


func _find_clash(command: BattleCommand) -> BattleCommand:
	for other in commands:
		if other != command and not other.resolved and command.is_clash_with(other):
			return other
	return null


func _has_command(participant: BattleParticipant) -> bool:
	for command in commands:
		if command.actor == participant:
			return true
	return false


func _is_valid_target(actor: BattleParticipant, target: BattleParticipant, card: CardData) -> bool:
	match card.target_rule:
		0: # Enemy
			return actor.data.team != target.data.team
		1: # Ally
			return actor != target and actor.data.team == target.data.team
		2: # Self
			return actor == target
	return false


func _check_winner() -> bool:
	var players_alive := not get_participants(CharacterData.Team.PLAYERS).is_empty()
	var enemies_alive := not get_participants(CharacterData.Team.ENEMIES).is_empty()
	if players_alive and enemies_alive:
		return false
	phase = Phase.FINISHED
	var winner := CharacterData.Team.PLAYERS if players_alive else CharacterData.Team.ENEMIES
	_add_log("Battle finished.")
	battle_finished.emit(winner)
	return true


func _add_log(text: String) -> void:
	log.append(text)
	message_logged.emit(text)
