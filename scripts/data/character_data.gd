extends Resource
class_name CharacterData

enum Team { PLAYERS, ENEMIES, NEUTRAL }

@export_group("Identity")
@export var id: String = ""
@export var character_name: String = "Unnamed character"
@export var portrait: Texture2D

@export_group("Battle stats")
@export var max_hp: int = 40
@export var max_stagger: int = 10
@export var max_light: int = 5
@export_enum("Players", "Enemies", "Neutral") var team: int = Team.NEUTRAL

@export_group("Cards")
@export var deck: DeckData
