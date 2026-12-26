class_name CommonsSounds
extends Node
## Lets those things in the Commons be heard that move or answer to blows.

@export var world: WorldSounds

@export_group("Cues")
@export var drum: SoundCue
@export var crack: SoundCue
@export var crash: SoundCue
@export var lid_open: SoundCue
@export var lid_shut: SoundCue
@export var pebble: SoundCue
@export var mending: SoundCue
@export var gust: SoundCue
@export var ribbon: SoundCue
@export var bell: SoundCue
@export var splash: SoundCue
@export var gulp: SoundCue


func listen_to(strikable: Strikable) -> void:
	var cue := drum if strikable.stuff == Strikable.Stuff.DRUM else crack
	strikable.struck.connect(func(_hit: HitDefinition) -> void: world.play(cue, strikable.global_position))
	if strikable is Breakable:
		(strikable as Breakable).broke.connect(func() -> void: world.play(crash, strikable.global_position))


func listen_to_lid(lid: EyeLid) -> void:
	lid.stirred.connect(func(opens: bool) -> void: world.play(lid_open if opens else lid_shut, lid.global_position))


func listen_to_cairns(cairns: Cairns) -> void:
	cairns.laid.connect(func(at: Vector3) -> void: world.play(pebble, at))


func listen_to_refuge(refuge: Refuge) -> void:
	refuge.soothed.connect(func(at: Vector3) -> void: world.play(mending, at))


func listen_to_masts(wind: MastWind) -> void:
	wind.blew.connect(func(at: Vector3) -> void: world.play(gust, at))


func listen_to_run(run: RibbonRun) -> void:
	run.blew.connect(func(at: Vector3) -> void: world.play(gust, at))
	run.passed.connect(func(at: Vector3) -> void: world.play(ribbon, at))
	run.finished.connect(func(at: Vector3) -> void: world.play(bell, at))


func listen_to_caravan(caravan: Caravan) -> void:
	for wagon in caravan.wagons():
		wagon.rang.connect(func() -> void: world.play(bell, wagon.global_position))


func listen_to_pool(pool: DrinkingPool) -> void:
	pool.wading.splashed.connect(func(at: Vector3, _force: float) -> void: world.play(splash, at))
	pool.drinking.drank.connect(func(at: Vector3) -> void: world.play(gulp, at))


func listen_to_descent(descent: Descent) -> void:
	descent.opened.connect(func() -> void: world.play(lid_open, descent.global_position))


## Everything that may be heard.
func all_streams() -> Array[AudioStream]:
	return drum.variations + crack.variations + crash.variations + lid_open.variations + lid_shut.variations + pebble.variations + mending.variations + gust.variations + ribbon.variations + bell.variations + splash.variations + gulp.variations
