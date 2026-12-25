extends TestCase
## Camps sleep while nobody is near, and stay empty once they are cleared.

const E := Emblem.Id

var _warden: CampWarden
var _out: Array[Inhabitant] = []
var _brains: Array[EnemyBrain] = []


func after_each() -> void:
	if _warden:
		_warden.free()
	for brain in _brains:
		brain.free()


func _camp(size: int, at := Vector2(0, 100)) -> Camp:
	var definition := CampDefinition.new()
	definition.at = at
	for index in size:
		var member := CampMember.new()
		member.definition = load("res://data/enemies/grunt.tres")
		definition.members.append(member)
	return Camp.new(E.FANG, definition)


func _watch(camps: Array[Camp]) -> void:
	_warden = CampWarden.new()
	_warden.camps = camps
	_warden.called_up.connect(func(who: Inhabitant) -> void:
		who.brain = EnemyBrain.new()
		_brains.append(who.brain)
		_out.append(who))
	_warden.sent_home.connect(func(who: Inhabitant) -> void:
		who.brain = null
		_out.erase(who))


func _look(from: Vector3, times: int) -> void:
	for time in times:
		_warden.look_from(from)


func test_nobody_is_out_while_the_team_is_far() -> void:
	_watch([_camp(3)])
	_look(Vector3.ZERO, 10)
	check_equal(_out.size(), 0, "out")


func test_they_come_out_one_by_one_and_go_home_again() -> void:
	var camp := _camp(3)
	_watch([camp])
	_look(camp.middle, 1)
	check_equal(_out.size(), 1, "the first")
	_look(camp.middle, 9)
	check_equal(_out.size(), 3, "all")
	_look(camp.middle + Vector3(CampWarden.WAKE + 5.0, 0, 0), 3)
	check_equal(_out.size(), 3, "they stay for a while")
	_look(camp.middle + Vector3(CampWarden.SLEEP + 5.0, 0, 0), 1)
	check_equal(_out.size(), 0, "home")


func test_never_too_many_at_once() -> void:
	var camps: Array[Camp] = [_camp(6), _camp(6, Vector2(10, 110))]
	_watch(camps)
	_look(camps[0].middle, 30)
	check_equal(_out.size(), CampWarden.LIMIT, "out")
	check_equal(camps[0].count_out(), 6, "the nearer camp first")


func test_whoever_falls_does_not_come_back() -> void:
	var camp := _camp(2)
	var cleared := [0]
	camp.cleared.connect(func() -> void: cleared[0] += 1)
	_watch([camp])
	_look(camp.middle, 2)
	_out[0].fell.emit()
	check_equal(cleared[0], 0, "one is left")
	_look(Vector3.ZERO, 1)
	_look(camp.middle, 5)
	check_equal(camp.count_out(), 1, "only the other one")
	camp.left[0].fell.emit()
	check_equal(cleared[0], 1, "cleared")
	_look(camp.middle, 5)
	check(camp.is_cleared() and camp.count_out() == 0, "and empty for good")


func test_they_keep_to_their_camp_without_changing_others_of_their_kind() -> void:
	var kind := _camp(1).left[0].definition
	check(kind.leash < INF, "bound")
	check_equal((load("res://data/enemies/grunt.tres") as EnemyDefinition).leash, INF, "the kind itself is not")


func test_the_camps_of_all_lands_make_sense() -> void:
	for land in LandDefinition.all():
		for camp in land.camps:
			var at := CommonsPlan.spot(land.emblem, camp.at.x, camp.at.y)
			check(camp.members.size() <= CampWarden.LIMIT, "%s: all can be out at once" % land.title)
			check(camp.leash + camp.notice < CampWarden.SLEEP, "%s: nobody goes home in a fight" % land.title)
			check_equal(CommonsPlan.land_at(at), land.emblem, "%s: lies in it" % land.title)
			for member in camp.members:
				check(member.offset.length() < camp.wide - 1.0, "%s: inside the stakes" % land.title)
				check(Ridge.height(at + member.offset) < 0.3, "%s: not on a ridge" % land.title)
