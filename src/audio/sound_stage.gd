class_name SoundStage
extends Node
## Everything that is heard. It takes what the parts listen to and hands it to them, so that
## no other scene has to reach inside this one.

const CUE_FOLDERS: PackedStringArray = ["res://data/sounds", "res://data/sounds/combat"]
const MENU_HUSH := 7.0

@export var volume: VolumeSettings
@export var battle: Battle
@export var team: Team
@export var chain_attack: ChainAttack
@export var hud: Hud

## What is heard in peace, by the id of the place. The rest have the first track.
@export var calm_tracks: Dictionary[StringName, MusicTrack] = {}

var place: StringName

@export_group("Parts")
@export var mixer: SoundMixer
@export var watch: FightWatch
@export var score: ScoreLevel
@export var decks: Array[MusicDeck] = []
@export var fanfare: TakeoverFanfare
@export var combat: CombatSounds
@export var movement: MovementSounds
@export var team_sounds: TeamSounds
@export var menu_sounds: MenuSounds
@export var wind: WindSound


## Entering the tree comes before the parts' own _ready, where they start listening.
func _enter_tree() -> void:
	mixer.settings = volume
	decks[0].track = calm_tracks.get(place, decks[0].track)
	for part: Node in [watch, fanfare, combat, movement]:
		part.set(&"battle", battle)
	team_sounds.team = team
	team_sounds.chain_attack = chain_attack
	menu_sounds.menu = hud.menu


func _ready() -> void:
	hud.menu.opened.connect(score.hush.bind(&"menu", MENU_HUSH))
	hud.menu.closed.connect(score.release.bind(&"menu"))


## Everything that may be heard.
func all_streams() -> Array[AudioStream]:
	var streams: Array[AudioStream] = [fanfare.fanfare.stream, wind.stream]
	for deck in decks:
		streams.append(deck.track.stream)
	for folder in CUE_FOLDERS:
		for resource in ResourceFolder.load_all(folder):
			if resource is SoundCue:
				streams.append_array((resource as SoundCue).variations)
	return streams
