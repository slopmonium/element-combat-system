class_name Masonry
extends RefCounted
## Builds something large out of simple shapes: what is seen of it, what is seen of it only from
## close by, what shines by itself, what is solid about it, and what grows on it. Everything goes where [member place] says.

const TUFT_SEED := 3

## Moves whatever is added from here on.
var place := Transform3D.IDENTITY

var part := PartMesh.new()
var trifles := PartMesh.new()
var glow := PartMesh.new()
var leaves := Canopy.crowd()
var tufts := Crowd.new(GrassTuft.build(_seeded(TUFT_SEED)))

var _solid: PackedVector3Array = []
var _shapes := 0
var _is_trifling := false


## Moves everything that [param work] adds, on top of where it would go already.
func within(moved: Transform3D, work: Callable) -> void:
	var before := place
	place = place * moved
	work.call()
	place = before


## The same, for the usual case of a turn about the upright axis.
func at(where: Vector3, degrees: float, work: Callable) -> void:
	within(Transform3D(Basis(Vector3.UP, deg_to_rad(degrees)), where), work)


## What [param work] adds is too small to be seen from afar or to throw a shadow.
func up_close(work: Callable) -> void:
	var before := _is_trifling
	_is_trifling = true
	work.call()
	_is_trifling = before


## A box that is seen and solid. [param where] is its middle.
func block(size: Vector3, color: Color, where: Vector3, turned := Vector3.ZERO) -> void:
	trim(size, color, where, turned)
	bar(size, where, turned)


## A box that is only seen.
func trim(size: Vector3, color: Color, where: Vector3, turned := Vector3.ZERO) -> void:
	shape(PartMesh.new().box(size, color, Vector3.ZERO), _turned(where, turned))


## A box that is only solid.
func bar(size: Vector3, where: Vector3, turned := Vector3.ZERO) -> void:
	solid(PartMesh.new().box(size, Color.WHITE, where, turned))


## A box that shines.
func light(size: Vector3, color: Color, where: Vector3, turned := Vector3.ZERO) -> void:
	glow.merge(PartMesh.new().box(size, color, where, turned), place)


## Any other shape that shines.
func gleam(other: PartMesh, moved := Transform3D.IDENTITY) -> void:
	glow.merge(other, place * moved)


## Any other shape that is only seen. Unless it has a pattern laid on it already, it gets a
## piece of its own, along its longest side.
func shape(other: PartMesh, moved := Transform3D.IDENTITY) -> void:
	if other.uvs.is_empty() and not other.colors.is_empty():
		_shapes += 1
		Grain.lay(other, true, Vector2(fmod(_shapes * 6.18, 10.0), fmod(_shapes * 4.14, 10.0)))
	(trifles if _is_trifling else part).merge(other, place * moved)


static func _turned(where: Vector3, degrees: Vector3) -> Transform3D:
	return Transform3D(Basis.from_euler(degrees * PI / 180.0), where)


## Any other shape that is seen and solid.
func body(other: PartMesh, moved := Transform3D.IDENTITY) -> void:
	solid(other, moved)
	shape(other, moved)


## Makes a shape solid without showing it.
func solid(other: PartMesh, moved := Transform3D.IDENTITY) -> void:
	var to := place * moved
	for index in other.indices:
		_solid.append(to * other.vertices[index])


## A clump of leaves, for [Canopy].
func leaf(at_place: Vector3, wide: float, outward: Vector3, light: float, turned := false, give := 0.0) -> void:
	Canopy.add(leaves, place * at_place, wide * place.basis.get_scale().x, (place.basis * outward).normalized(), light, give, turned)


## A tuft of grass, for grass.gdshader. [param chance] turns it any way.
func tuft(at_place: Vector3, size: float, chance: RandomNumberGenerator, is_flower := false) -> void:
	var stands := Basis(Vector3.UP, chance.randf() * TAU).scaled(Vector3(size, size * chance.randf_range(0.8, 1.25), size))
	tufts.add(place * Transform3D(stands, at_place), Color(chance.randf(), 1.0 if is_flower else 0.0, 0.0))


func collision() -> ConcavePolygonShape3D:
	var shape_of_all := ConcavePolygonShape3D.new()
	shape_of_all.set_faces(_solid)
	shape_of_all.backface_collision = true
	return shape_of_all


static func _seeded(seed: int) -> RandomNumberGenerator:
	var chance := RandomNumberGenerator.new()
	chance.seed = seed
	return chance
