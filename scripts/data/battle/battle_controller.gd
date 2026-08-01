extends Control

const CARD_VIEW_SCENE := preload("res://scenes/card_view.tscn")

@export var encounter: EncounterData

@onready var round_label: Label = %RoundLabel
@onready var roster_label: Label = %RosterLabel
@onready var cards_box: Control = %CardsBox
@onready var log_box: RichTextLabel = %LogBox
@onready var resolve_button: Button = %ResolveButton
@onready var restart_button: Button = %RestartButton

var battle: BattleManager
var _dealt_round: int = -1


func _ready() -> void:
	battle = BattleManager.new()
	add_child(battle)
	battle.battle_changed.connect(refresh)
	battle.battle_finished.connect(_on_battle_finished)
	resolve_button.pressed.connect(_on_resolve_pressed)
	restart_button.pressed.connect(_on_restart_pressed)
	call_deferred("_start_assigned_encounter")


func _start_assigned_encounter() -> void:
	if encounter != null:
		battle.start_encounter(encounter)
	else:
		round_label.text = "Assign an EncounterData resource in the Inspector."


func refresh() -> void:
	if battle == null:
		return
	round_label.text = "Round %d" % battle.round
	roster_label.text = _make_roster_text()
	log_box.text = "\n".join(battle.log)
	log_box.scroll_to_line(log_box.get_line_count())
	_rebuild_hand(battle.round != _dealt_round)
	resolve_button.disabled = battle.phase != BattleManager.Phase.PLANNING


func _rebuild_hand(animate_deal: bool) -> void:
	for child in cards_box.get_children():
		child.queue_free()
	var player := _controlled_player()
	if player == null:
		return
	var player_has_command := false
	for command in battle.commands:
		if command.actor == player:
			player_has_command = true
	var card_width := 150.0
	var card_spacing := 12.0
	var total_width := player.hand.size() * card_width + maxi(0, player.hand.size() - 1) * card_spacing
	var start_x := maxi(0.0, (cards_box.size.x - total_width) * 0.5)
	for card_index in range(player.hand.size()):
		var card := player.hand[card_index]
		var card_view := CARD_VIEW_SCENE.instantiate() as Button
		var is_disabled := player_has_command or battle.phase != 1 or card.cost > player.light
		card_view.text = "%s\n%s\nLight: %d" % [card.card_name, _dice_text(card), card.cost]
		card_view.tooltip_text = card.description
		card_view.disabled = is_disabled
		card_view.pressed.connect(_on_card_pressed.bind(card_index))
		cards_box.add_child(card_view)
		var target_position := Vector2(start_x + card_index * (card_width + card_spacing), 0)
		card_view.position = target_position
		if animate_deal:
			_animate_card_deal(card_view, target_position, card_index)
	_dealt_round = battle.round


func _animate_card_deal(card_view: Button, target_position: Vector2, card_index: int) -> void:
	card_view.position = target_position + Vector2(0, 180)
	card_view.modulate = Color.WHITE
	var tween := create_tween()
	tween.tween_property(card_view, "position", target_position, 0.35).set_delay(card_index * 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _dice_text(card: CardData) -> String:
	var values: Array[String] = []
	for die in card.dice:
		if die != null:
			values.append("%d–%d" % [die.min_value, die.max_value])
	return "Dice: " + ", ".join(values)

func _on_card_pressed(card_index: int) -> void:
	var player := _controlled_player()
	var enemies := battle.get_participants(CharacterData.Team.ENEMIES)
	if player == null or enemies.is_empty():
		return
	battle.plan_card(player, enemies[0], card_index)
	refresh()


func _on_resolve_pressed() -> void:
	battle.plan_enemy_actions()
	battle.resolve_round()


func _on_restart_pressed() -> void:
	if encounter != null:
		battle.start_encounter(encounter)


func _on_battle_finished(winner: int) -> void:
	var winner_name := "Players" if winner == CharacterData.Team.PLAYERS else "Enemies"
	round_label.text = "%s win!" % winner_name
	resolve_button.disabled = true


func _controlled_player() -> BattleParticipant:
	var players := battle.get_participants(CharacterData.Team.PLAYERS)
	return players[0] if not players.is_empty() else null


func _make_roster_text() -> String:
	var lines: Array[String] = []
	for participant in battle.participants:
		var state := "DEFEATED" if participant.defeated else "HP %d/%d | Stagger %d | Light %d | Speed %d" % [participant.hp, participant.data.max_hp, participant.stagger, participant.light, participant.speed]
		lines.append("%s — %s" % [participant.data.character_name, state])
	return "\n".join(lines)
