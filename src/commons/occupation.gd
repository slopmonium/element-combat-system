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
			liberation.count_in(_put_up(land, index))
		var sign := LandSign.new(land.emblem)
		sign.position = CommonsStonework.on_ground(CommonsPlan.spot(land.emblem, land.sign_at.x, land.sign_at.z), land.sign_at.y)
		sign.rotation.y = Court.yaw_of(land.emblem)
		add_child(sign)
		liberation.freed.connect(func(freed: Emblem.Id) -> void:
			if freed == land.emblem:
				sign.show_free())


func camps() -> Array[Camp]:
	return _camps


## The one that travels.
func caravan() -> Caravan:
	return _caravan


func _put_up(land: LandDefinition, index: int) -> Camp:
	var camp := Camp.new(land.emblem, land.camps[index])
	_camps.append(camp)
	if land.camps[index].travels:
		_caravan = Caravan.new(camp, land.camps[index])
		add_child(_caravan)
		return camp
	var site := CampSites.of("commons_camp_%d_%d" % [land.emblem, index], land.emblem, land.camps[index])
	site.position = camp.middle
	site.rotation.y = Court.yaw_of(land.emblem) + PI # its way in faces the court
	add_child(site)
	camp.cleared.connect(site.show_cleared)
	camp.alarmed.connect(site.show_alarmed)
	return camp
