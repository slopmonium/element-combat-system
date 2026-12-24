class_name Tarry
extends Place
## The town of Tarry, one night long.

@export var atmosphere: Atmosphere
@export var pasture: Pasture
@export var drops: HangingDrops
@export var trace: WalkerTrace
@export var keeper: LampKeeper
@export var lure: MothLure
@export var road_end: RoadEnd
@export var sounds: TarrySounds
@export var room: StarRoom

var _inhabitants: Array[Inhabitant] = []


func _ready() -> void:
	pasture.dress(TarryGrowth.ground())
	road_end.way_out.used.connect(left.emit)
	sounds.hushed.connect(hushed.emit)


func _process(delta: float) -> void:
	Wind.advance(delta)


func welcome(team: Team) -> void:
	trace.team = team
	keeper.team = team


func settled() -> void:
	lure.watch(_inhabitants)


func inhabitants() -> Array[Inhabitant]:
	if _inhabitants.is_empty():
		_inhabitants = TarryDwellers.all()
	return _inhabitants


func build_the_rest() -> void:
	room.furnish(self)


func streams() -> Array[AudioStream]:
	return sounds.all_streams()


func show_quality(quality: GraphicsQuality, advanced: bool) -> void:
	atmosphere.show_quality(quality, advanced)
	pasture.show_foliage(quality.foliage)
	drops.show_effects(quality.effects)
	WorldMaterial.show_detail(quality.surface_detail, quality.reflections != GraphicsQuality.Reflections.OFF)
