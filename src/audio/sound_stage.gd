class_name SoundStage
extends Node
## Everything that is heard. It takes what the parts listen to and hands it to them, so that
## no other scene has to reach inside this one.

const CUE_FOLDERS: PackedStringArray = ["res://data/sounds", "res://data/sounds/combat"]
const MENU_HUSH := 7.0
const SILENCE := 70.0

@export var volume: VolumeSettings
@export var battle: Battle
@export var team: Team
@export var succession: Succession
@export var chain_attack: ChainAttack
@export var hud: Hud
@export var attention: Attention

## What is heard while nothing happens.
var voice: PlaceVoice:
	set(value):
		voice = value
		decks[0].track = voice.calm
		wind.stream = voice.wind

@export_group("Parts")
@export var mixer: SoundMixer
@export var watch: FightWatch
@export var score: ScoreLevel
@export var decks: Array[MusicDeck] = []
@export var fanfare: TakeoverFanfare
@export var combat: CombatSounds
@export var bursts: BurstSounds
@export var pack: PackSounds
@export var voices: VoiceSounds
@export var movement: MovementSounds
@export var doubles: DoublesSounds
@export var downfall: DownfallSounds
@export var crown: CrownSounds
@export var team_sounds: TeamSounds
@export var menu_sounds: MenuSounds
@export var wind: WindSound
@export var reading: ReadingSounds


## Entering the tree comes before the parts' own _ready, where they start listening.
func _enter_tree() -> void:
	mixer.settings = volume
	reading.attention = attention
	for part: Node in [watch, fanfare, combat, bursts, pack, voices, movement, doubles, downfall]:
		part.set(&"battle", battle)
	crown.succession = succession
	team_sounds.team = team
	team_sounds.chain_attack = chain_attack
	menu_sounds.menu = hud.menu
	menu_sounds.training = hud.training


func _ready() -> void:
	hud.menu.opened.connect(score.hush.bind(&"menu", MENU_HUSH))
	hud.menu.closed.connect(score.release.bind(&"menu"))


## Something in the world wants the music to be silent, or to go on.
func hush(is_quiet: bool) -> void:
	if is_quiet:
		score.hush(&"place", SILENCE)
	else:
		score.release(&"place")


## Everything that may be heard, but for what belongs to one place only.
func all_streams() -> Array[AudioStream]:
	var streams: Array[AudioStream] = [fanfare.fanfare.stream]
	if voice.wind:
		streams.append(voice.wind)
	for deck in decks:
		streams.append(deck.track.stream)
	for folder in CUE_FOLDERS:
		for resource in ResourceFolder.load_all(folder):
			if resource is SoundCue:
				streams.append_array((resource as SoundCue).variations)
	for score in BurstSounds.all():
		streams.append_array(score.streams())
	for creature in CreatureVoice.all():
		streams.append_array(creature.streams())
	return streams
