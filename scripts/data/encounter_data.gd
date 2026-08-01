extends Resource
class_name EncounterData

## A complete battle setup editable from the Godot Inspector.
@export_group("Identity")
@export var encounter_name: String = "New encounter"

@export_group("Participants")
@export var characters: Array[CharacterData] = []

@export_group("Rules")
@export_range(1, 12) var starting_hand_size: int = 4
@export_range(1, 10) var light_per_round: int = 1
