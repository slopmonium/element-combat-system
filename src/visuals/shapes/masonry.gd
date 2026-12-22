class_name Masonry
extends RefCounted
## Builds something large out of simple shapes: what is seen of it, what shines by itself,
## and what is solid about it. Everything goes where [member place] says.

## Moves whatever is added from here on.
var place := Transform3D.IDENTITY

var part := PartMesh.new()
var glow := PartMesh.new()

var _solid: PackedVector3Array = []


## Moves everything that [param work] adds, on top of where it would go already.
func within(moved: Transform3D, work: Callable) -> void:
	var before := place
	place = place * moved
	work.call()
	place = before


## The same, for the usual case of a turn about the upright axis.
func at(where: Vector3, degrees: float, work: Callable) -> void:
	within(Transform3D(Basis(Vector3.UP, deg_to_rad(degrees)), where), work)


## A box that is seen and solid. [param where] is its middle.
func block(size: Vector3, color: Color, where: Vector3, turned := Vector3.ZERO) -> void:
	trim(size, color, where, turned)
	bar(size, where, turned)


## A box that is only seen.
func trim(size: Vector3, color: Color, where: Vector3, turned := Vector3.ZERO) -> void:
	part.merge(PartMesh.new().box(size, color, where, turned), place)


## A box that is only solid.
func bar(size: Vector3, where: Vector3, turned := Vector3.ZERO) -> void:
	solid(PartMesh.new().box(size, Color.WHITE, where, turned))


## A box that shines.
func light(size: Vector3, color: Color, where: Vector3, turned := Vector3.ZERO) -> void:
	glow.merge(PartMesh.new().box(size, color, where, turned), place)


## Any other shape that is only seen.
func shape(other: PartMesh, moved := Transform3D.IDENTITY) -> void:
	part.merge(other, place * moved)


## Makes a shape solid without showing it.
func solid(other: PartMesh, moved := Transform3D.IDENTITY) -> void:
	var to := place * moved
	for index in other.indices:
		_solid.append(to * other.vertices[index])


func collision() -> ConcavePolygonShape3D:
	var shape_of_all := ConcavePolygonShape3D.new()
	shape_of_all.set_faces(_solid)
	shape_of_all.backface_collision = true
	return shape_of_all
