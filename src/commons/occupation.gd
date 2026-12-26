class_name Occupation
extends Node3D
## Who holds which land, for everyone to see: puts up the camps and the signs over the lands,
## and lets both show what [Liberation] knows.

var _camps: Array[Camp] = []
var _caravan: Caravan


func begin(lands: Array[LandDefinition], liberation: Liberation) -> void:
	for land in lands:
		if land.camps.is_empty():
			continue
		for index in land.camps.size():
			var camp := _put_up(land, index)
			if not camp.is_apart:
				liberation.count_in(camp)
		var sign := LandSign.new(land.emblem)
		sign.position = CommonsStonework.on_ground(CommonsPlan.spot(land.emblem, land.sign_at.x, land.sign_at.z), land.sign_at.y)
		sign.rotation.y = Court.yaw_of(land.emblem)
		add_child(sign)
		liberation.freed.connect(func(freed: Emblem.Id) -> void:
			if freed == land.emblem:
				sign.show_free())


## Camps that were cleared earlier in this visit stay so. Writes into [param memory] which ones are.
func remember(memory: Dictionary) -> void:
	var cleared: Array = memory.get_or_add(&"cleared_camps", [])
	for index in _camps.size():
		if index in cleared:
			_camps[index].stay_away()
		else:
			_camps[index].cleared.connect(func() -> void: cleared.append(index), CONNECT_ONE_SHOT)


func camps() -> Array[Camp]:
	return _camps


## The one that travels.
func caravan() -> Caravan:
	return _caravan


## The first camp in which one of this kind lives, those apart before all others.
func camp_of(kind: StringName) -> Camp:
	var homes := _camps.filter(func(camp: Camp) -> bool: return camp.is_home_of(kind))
	homes.sort_custom(func(one: Camp, other: Camp) -> bool: return one.is_apart and not other.is_apart)
	return homes[0]


func _put_up(land: LandDefinition, index: int) -> Camp:
	var camp := Camp.new(land.emblem, land.camps[index])
	_camps.append(camp)
	if land.camps[index].travels:
		_caravan = Caravan.new(camp, land.camps[index])
		add_child(_caravan)
		return camp
	if land.camps[index].look == CampDefinition.Look.NONE:
		return camp
	var site := CampSites.of("commons_camp_%d_%d" % [land.emblem, index], land.emblem, land.camps[index])
	site.position = camp.middle
	site.rotation.y = Court.yaw_of(land.emblem) + PI # its way in faces the court
	add_child(site)
	camp.cleared.connect(site.show_cleared)
	camp.alarmed.connect(site.show_alarmed)
	return camp
