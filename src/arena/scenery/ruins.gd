class_name Ruins
extends Node3D
## What is left of the court's walls: broken parapets, columns at the corners, fallen blocks.

const SEED := 11
## How far the usual gap in a parapet reaches to each side, behind the emblem's stone.
const NARROW := 1.6

## Wide enough to pass on both sides of the stone, for a court that can be left.
@export var gap := NARROW


func _ready() -> void:
	var walls := MeshInstance3D.new()
	walls.mesh = ReadyMade.take("ruins" if gap == NARROW else "ruins_%.1f" % gap, _build)
	walls.material_override = WorldMaterial.stone(0.75)
	add_child(walls)
	if gap > NARROW:
		_add_solid(walls)


func _add_solid(walls: MeshInstance3D) -> void:
	var collider := CollisionShape3D.new()
	collider.shape = ReadyMade.take("ruins_%.1f_solid" % gap, func() -> Shape3D: return walls.mesh.create_trimesh_shape())
	var solid := StaticBody3D.new()
	solid.collision_layer = Ground.SOLID
	solid.add_child(collider)
	add_child(solid)


func _build() -> ArrayMesh:
	var chance := RandomNumberGenerator.new()
	chance.seed = SEED
	var part := PartMesh.new()
	for emblem in Emblem.ALL:
		_add_parapet(part, emblem, chance)
		_add_column(part, Court.corner_after(emblem) * 1.035, chance)
	_add_rubble(part, chance)
	return part.faceted().mesh()


func _add_parapet(part: PartMesh, emblem: Emblem.Id, chance: RandomNumberGenerator) -> void:
	const BLOCK := 1.35
	var side := Court.corner_radius()
	var basis := Basis(Vector3.UP, Court.yaw_of(emblem))
	var middle := Court.direction_of(emblem) * (Court.APOTHEM + 0.42)
	var count := floori(side / BLOCK)
	for index in count:
		var along := (index + 0.5) * BLOCK - side / 2.0 + 0.2
		if absf(along) < gap or chance.randf() < 0.12:
			continue
		var height := chance.randf_range(0.42, 0.62)
		var tone := WorldMaterial.WORN.lerp(WorldMaterial.PALE, chance.randf())
		_add_block(part, Vector3(BLOCK * 0.97, height, 0.72), tone, middle + basis * Vector3(along, height / 2.0 - 0.02, chance.randf_range(-0.04, 0.04)), basis, chance, 1.5)
		if chance.randf() < 0.5:
			_add_block(part, Vector3(BLOCK * 1.02, 0.16, 0.9), WorldMaterial.PALE, middle + basis * Vector3(along, height + 0.07, 0), basis, chance, 1.0)


func _add_column(part: PartMesh, at: Vector3, chance: RandomNumberGenerator) -> void:
	var height := chance.randf_range(2.6, 7.4)
	part.box(Vector3(1.9, 0.5, 1.9), WorldMaterial.DEEP, at + Vector3(0, 0.2, 0), Vector3(0, chance.randf() * 90.0, 0))
	part.merge(PartMesh.new().loft([[0.4, 0.82, 0.82], [0.62, 0.86, 0.86], [0.8, 0.66, 0.66]], WorldMaterial.WORN, 12), Transform3D(Basis.IDENTITY, at))
	var drums := ceili(height / 1.25)
	for index in drums:
		var low := 0.8 + index * height / drums
		var high := low + height / drums
		var width := lerpf(0.66, 0.56, float(index) / drums)
		# Closed below as well, and worn at the edges, which leaves a groove between drums.
		var profile := [[low, 0.01, 0.01], [low, width * 0.93, width * 0.93], [low + 0.05, width, width], [high - 0.05, width * 0.98, width * 0.98], [high, width * 0.91, width * 0.91], [high, 0.01, 0.01]]
		var slip := Vector3(chance.randf_range(-0.04, 0.04), 0, chance.randf_range(-0.04, 0.04))
		var tone := WorldMaterial.PALE.lerp(WorldMaterial.WORN, chance.randf() * 0.7)
		part.merge(PartMesh.new().loft(profile, tone, 12), Transform3D(Basis(Vector3.UP, chance.randf()), at + slip))
	if height > 6.0:
		part.box(Vector3(1.7, 0.4, 1.7), WorldMaterial.PALE, at + Vector3(0, height + 0.98, 0))
		part.box(Vector3(1.45, 0.12, 1.45), WorldMaterial.GOLD, at + Vector3(0, height + 0.76, 0))


func _add_rubble(part: PartMesh, chance: RandomNumberGenerator) -> void:
	for index in 34:
		var angle := chance.randf() * TAU
		var away := chance.randf_range(20.6, 25.5)
		var size := Vector3(chance.randf_range(0.4, 1.5), chance.randf_range(0.3, 0.9), chance.randf_range(0.4, 1.1))
		var at := Vector3(sin(angle) * away, size.y * 0.25 - 0.1, cos(angle) * away)
		_add_block(part, size, WorldMaterial.WORN.lerp(WorldMaterial.PALE, chance.randf()), at, Basis(Vector3.UP, chance.randf() * TAU), chance, 14.0)


## A block with a slight tilt, as things settle.
func _add_block(part: PartMesh, size: Vector3, color: Color, at: Vector3, basis: Basis, chance: RandomNumberGenerator, tilt: float) -> void:
	var lean := Basis.from_euler(Vector3(deg_to_rad(chance.randf_range(-tilt, tilt)), 0, deg_to_rad(chance.randf_range(-tilt, tilt))))
	part.merge(PartMesh.new().box(size, color, Vector3.ZERO), Transform3D(basis * lean, at))
