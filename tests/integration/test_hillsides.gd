extends TestCase
## What lies on the ground lies on it wherever that is, also high up on a hillside.

## Far above the floor of the fixture, and steeper than most of the Commons.
const HEIGHT := 20.0
const SLOPE := 18.0

var _fixture: BattleFixture


func after_each() -> void:
	if _fixture:
		_fixture.free()
	_fixture = null


func _raise_hill() -> void:
	_fixture = BattleFixture.create(tree)
	var shape := BoxShape3D.new()
	shape.size = Vector3(60, 1, 60)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	var hill := StaticBody3D.new()
	hill.add_child(collider)
	hill.rotation.x = deg_to_rad(SLOPE)
	hill.position.y = HEIGHT
	_fixture.add_child(hill)
	await _fixture.pass_time(0.05)


func _ground(at: Vector3) -> Vector3:
	return Ground.under(_fixture, Vector3(at.x, HEIGHT, at.z), 15.0, 15.0)


## How far the marking is above the ground at its lowest and at its highest corner.
func _gaps(patch: GroundPatch) -> Vector2:
	var result := Vector2(INF, -INF)
	for corner: Vector3 in patch.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var at := patch.global_transform * corner
		var gap := at.y - _ground(at).y
		result = Vector2(minf(result.x, gap), maxf(result.y, gap))
	return result


func _check_lies(patch: GroundPatch, what: String) -> void:
	var gaps := _gaps(patch)
	check(gaps.x > 0.0 and gaps.y < 0.2, "%s lies on the ground: %.2f to %.2f m above it" % [what, gaps.x, gaps.y])


func test_the_skills_that_leave_something_leave_it_on_the_hillside() -> void:
	for id: String in ["verity", "isolde", "oma", "wren"]:
		await _raise_hill()
		var fields: Array[LingeringField] = []
		_fixture.battle.field_placed.connect(func(field: LingeringField) -> void: fields.append(field))
		var hero := _fixture.add_character(id, _ground(Vector3.ZERO))
		var foe := _fixture.add_enemy("grunt", Emblem.Id.NONE, _ground(Vector3(0, 0, -2.4)))
		var struck := [false]
		foe.combatant.hit_taken.connect(func(_report: HitReport) -> void: struck[0] = true)
		await _fixture.pass_time(0.2)
		hero.use((hero.definition as CharacterDefinition).skill, Vector3.FORWARD)
		await _fixture.pass_time(0.75)
		check(not fields.is_empty(), "%s leaves something" % id)
		var field := fields[0]
		check(absf(field.global_position.y - _ground(field.global_position).y) < 0.3, "%s's is on the ground, not %.1f m off it" % [id, field.global_position.y - _ground(field.global_position).y])
		var look := FieldLook.new(field)
		field.add_child(look)
		var patch: GroundPatch = look.find_children("*", "GroundPatch", true, false)[0]
		patch.settle()
		_check_lies(patch, id)
		check(struck[0], "%s's strikes whoever stands there" % id)
		_fixture.free()
		_fixture = null


func test_a_warning_is_seen_uphill_and_downhill() -> void:
	await _raise_hill()
	var from := [Transform3D(Basis.looking_at(Vector3(1, 0, -1)), _ground(Vector3.ZERO))]
	for area: DangerArea in [DangerArea.fan(6.0, 360.0), DangerArea.fan(5.0, 90.0), DangerArea.lane(9.0, 2.0)]:
		var mark := DangerMark.new(area, 5.0, func() -> Transform3D: return from[0])
		_fixture.add_child(mark)
		_check_lies(mark, "a mark")
		from[0] = Transform3D(Basis.looking_at(Vector3.BACK), _ground(Vector3(3, 0, 4)))
		await tree.process_frame
		await tree.process_frame
		_check_lies(mark, "one that moved on")
		mark.free()


func test_a_wall_does_not_pull_a_marking_up() -> void:
	_fixture = BattleFixture.create(tree)
	var shape := BoxShape3D.new()
	shape.size = Vector3(4, 12, 4)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(4, 0, 0)
	var wall := StaticBody3D.new()
	wall.add_child(collider)
	_fixture.add_child(wall)
	await _fixture.pass_time(0.05)
	var patch := GroundPatch.new(Vector2.ONE * 8.0, null, 0.05)
	_fixture.add_child(patch)
	check(patch.mesh.get_aabb().size.y < 0.01, "it stays level")
