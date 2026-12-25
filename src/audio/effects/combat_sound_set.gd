class_name CombatSoundSet
extends Resource
## Which cue goes with what happens in a fight.

@export_group("Weapons")
@export var swings: Dictionary[FigureDefinition.Weapon, SoundCue] = {}
@export var heavy_swing: SoundCue
@export var blows: Dictionary[FigureDefinition.Weapon, SoundCue] = {}
@export var heavy_blow: SoundCue
## A blow that a shelter kept off.
@export var held: SoundCue
@export var shot: SoundCue
## Somebody turns into loose pages, or comes out of them.
@export var pages: SoundCue
## Somebody is tied to whoever shelters them, and that thread is cut.
@export var tied: SoundCue
@export var torn: SoundCue
@export_group("Blasts")
## When something is thrown, by what it is.
@export var lobs: Dictionary[BlastDefinition.Style, SoundCue] = {}
## Burning down on somebody who has fallen.
@export var fuse: SoundCue
@export var blasts: Dictionary[BlastDefinition.Style, SoundCue] = {}
@export var heavy_blast: SoundCue
@export_group("Turning points")
@export var parry: SoundCue
@export var stagger: SoundCue
@export var defeat: SoundCue
@export var ultimate: SoundCue
@export var rally: SoundCue
@export_group("Warnings")
## An attack that can be parried.
@export var glint: SoundCue
## One that cannot.
@export var danger: SoundCue
@export_group("Ideology")
@export var emblems: Dictionary[Emblem.Id, SoundCue] = {}
@export var reactions: Dictionary[ReactionDefinition.Family, SoundCue] = {}


func swing_of(weapon: FigureDefinition.Weapon, heavy: bool) -> SoundCue:
	return heavy_swing if heavy else swings.get(weapon)


func blow_of(weapon: FigureDefinition.Weapon, heavy: bool) -> SoundCue:
	return heavy_blow if heavy else blows.get(weapon)
