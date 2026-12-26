class_name GlyphStone
extends RoomDevice
## A stone with an emblem on it, that can be struck.

signal struck

const STONE := Color("4f4763")
const DARK := 0.55
const LIT := 1.5

var emblem: Emblem.Id

var _strikable := Strikable.new(Strikable.Stuff.WOOD, 1.1)
var _skin: GlowSkin


func _init(shows: Emblem.Id) -> void:
	emblem = shows
	_skin = GlowSkin.new(EmblemCatalog.color_of(shows), DARK)
	add_child(seen(PartMesh.new().box(Vector3(1.3, 2.3, 0.7), STONE, Vector3.UP * 1.15).box(Vector3(1.6, 0.3, 1.0), STONE.darkened(0.2), Vector3.UP * 0.15).mesh(), WorldMaterial.stone(0.1)))
	for turn: float in [0.0, PI]:
		var glyph := seen(EmblemGlyph.mesh(shows), _skin.material)
		glyph.rotation.y = turn
		glyph.scale = Vector3.ONE * 0.85
		glyph.position = Vector3(0, 1.4, 0.38 * cos(turn))
		add_child(glyph)
	_strikable.position.y = 1.0
	_strikable.struck.connect(func(_hit: HitDefinition) -> void: struck.emit())
	add_child(_strikable)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.3, 2.3, 0.7)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 1.15
	var body := StaticBody3D.new()
	body.collision_layer = Ground.SOLID
	body.collision_mask = 0
	body.add_child(collider)
	add_child(body)


func host(in_battle: Battle, for_team: Team) -> void:
	super(in_battle, for_team)
	_strikable.watch(in_battle)


func show_lit(is_lit: bool) -> void:
	_skin.turn(LIT if is_lit else DARK, self)
