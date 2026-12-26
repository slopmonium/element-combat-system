class_name Commons
extends Place
## The Commons: a wide island with the court in its middle and the lands of the six emblems
## around it.

@export var atmosphere: Atmosphere
@export var signs: RulerSigns
@export var land: CommonsLand
@export var pasture: Pasture
@export var woods: Woods
@export var petals: Petals
@export var motes: Motes
@export var warden: CampWarden
@export var occupation: Occupation
@export var drums: WarDrums
@export var eye: ClosedEye
@export var hearth: HearthTree
@export var crown: GreatCrown
@export var cairns: Cairns
@export var mast_wind: MastWind
@export var run: RibbonRun
@export var pool: DrinkingPool
@export var visits: NightVisits
@export var descent: Descent
@export var sounds: CommonsSounds

const ID := &"commons"
## Where the way under the court leads.
const BELOW := &"roots"

## Who holds the lands. Whatever is to come of a freed land can listen here, as the signs and the
## way under the court do.
var liberation := Liberation.new()


func _ready() -> void:
	var lands := LandDefinition.all()
	land.raise(CommonsGrowth.new(lands))
	pasture.dress(land.pasture_ground())
	woods.plant(lands)
	occupation.begin(lands, liberation)
	warden.camps = occupation.camps()
	visits.camp = occupation.camp_of(&"behemoth")
	warden.called_up.connect(called_up.emit)
	warden.sent_home.connect(sent_home.emit)
	drums.beaten.connect(warden.raise_alarm)
	sounds.listen_to_lid(eye.lid)
	sounds.listen_to_cairns(cairns)
	sounds.listen_to_refuge(hearth.refuge)
	sounds.listen_to_masts(mast_wind)
	sounds.listen_to_run(run)
	sounds.listen_to_caravan(occupation.caravan())
	sounds.listen_to_pool(pool)
	sounds.listen_to_descent(descent)
	if Visit.came_from == BELOW:
		descent.open(true)
	descent.follow(liberation)
	descent.entered.connect(bound_for.emit.bind(BELOW))
	occupation.remember(Visit.memory_of(ID))


## Whoever comes up from below stands at the head of the steps.
func welcome_from(other: StringName) -> void:
	if other == BELOW:
		arrival = Descent.way_out() + Vector3.UP * CommonsPlan.RISE
		arrival_yaw = 180.0


func _process(delta: float) -> void:
	Wind.advance(delta)


func host(battle: Battle) -> void:
	hearth.refuge.host(battle)
	pool.wading.host(battle)
	for strikable: Strikable in get_tree().get_nodes_in_group(Strikable.GROUP):
		strikable.watch(battle)
		sounds.listen_to(strikable)


func watch(compass: Compass) -> void:
	signs.follow(compass)


func welcome(team: Team) -> void:
	warden.team = team
	eye.team = team
	hearth.refuge.team = team
	mast_wind.rider.team = team
	run.team = team
	pool.wading.team = team
	pool.drinking.team = team
	visits.team = team
	descent.team = team


func show_quality(quality: GraphicsQuality, advanced: bool) -> void:
	atmosphere.show_quality(quality, advanced)
	pasture.show_foliage(quality.foliage)
	petals.show_foliage(quality.foliage)
	motes.show_effects(quality.effects)
	hearth.show_effects(quality.effects)
	crown.show_distance(quality.view_distance)
	land.show_distance(quality.view_distance)
	woods.show_distance(quality.view_distance)
	WorldMaterial.show_detail(quality.surface_detail, quality.reflections != GraphicsQuality.Reflections.OFF)


func streams() -> Array[AudioStream]:
	return sounds.all_streams()
