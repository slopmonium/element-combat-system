class_name GlyphStone
extends RoomDevice
## A stone with an emblem on it, that can be struck. Writing around its foot shines as long as it is lit.
## Between the lens and the fighter it thins out, because one fights right beside it.

signal struck

const STONE := Color("4f4763")
const TRIM := Color("9a86b8")
const RING := 1.55
const WRITING := 0.42
const DARK := 0.55
const LIT := 1.5

static var _slab: ArrayMesh
static var _ring: ArrayMesh

var emblem: Emblem.Id

var _strikable := Strikable.new(Strikable.Stuff.WOOD, 1.1)
var _skin: GlowSkin
var _sign: ShaderMaterial
var _tween: Tween


func _init(shows: Emblem.Id) -> void:
	emblem = shows
	_skin = GlowSkin.new(EmblemCatalog.color_of(shows), DARK)
	if _slab == null:
		_slab = _carved()
		var chance := RandomNumberGenerator.new()
		chance.seed = 4
		_ring = ScriptWork.ring(RING, WRITING, chance).mesh()
	add_child(seen(_slab, WorldMaterial.bars()))
	var writing := seen(_ring, _skin.material)
	writing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	writing.position.y = 0.05
	add_child(writing)
	_sign = WorldMaterial.bars(DARK)
	add_child(seen(_painted(shows), _sign))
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
	var strength := LIT if is_lit else DARK
	_skin.turn(strength, self)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_sign, "shader_parameter/shine", strength, GlowSkin.SECONDS)


## Its emblem on both sides.
static func _painted(shows: Emblem.Id) -> ArrayMesh:
	var part := PartMesh.new()
	for side: float in [-1.0, 1.0]:
		part.add(EmblemGlyph.mesh(shows), EmblemCatalog.color_of(shows), Vector3(0, 1.4, side * 0.38), Vector3(0, 90.0 - side * 90.0, 0), Vector3.ONE * 0.85)
	return part.mesh()


## A slab with a gable, framed on both sides.
static func _carved() -> ArrayMesh:
	var part := PartMesh.new().box(Vector3(1.3, 2.3, 0.6), STONE, Vector3.UP * 1.15)
	part.box(Vector3(1.6, 0.3, 1.0), STONE.darkened(0.25), Vector3.UP * 0.15).box(Vector3(1.45, 0.16, 0.84), STONE.lightened(0.1), Vector3.UP * 0.38)
	part.box(Vector3(0.92, 0.92, 0.56), STONE, Vector3.UP * 2.3, Vector3(0, 0, 45))
	for side: float in [-1.0, 1.0]:
		part.box(Vector3(0.12, 1.95, 0.74), TRIM, Vector3(side * 0.62, 1.4, 0))
		part.box(Vector3(1.02, 0.12, 0.74), TRIM, Vector3(side * 0.34, 2.66, 0), Vector3(0, 0, side * -45.0))
	return part.mesh()
